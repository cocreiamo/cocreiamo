// Compares the schema of every D1 database of the Workers with the schema its migrations describe (R-D1).
//
// The migrations of a Worker (the folder `migrations/` its wrangler.jsonc names) are replayed into a
// throwaway SQLite file; the live schema is read from the database through the Cloudflare API with the
// token that only reads, and written into a second file; `atlas schema diff` (Atlas CLI, set up by
// ariga/setup-atlas) compares the two. Atlas cannot reach D1 itself and wrangler keeps its own table of
// applied migrations, so neither `migrate drift` nor the atlas-action steps fit (in-house.cue).
// Only what Atlas says in its comments (an object and an action, never a row or a value) is printed.
import {
    existsSync,
    mkdirSync,
    readdirSync,
    readFileSync,
    rmSync,
} from "node:fs";
import { DatabaseSync } from "node:sqlite";
import { join } from "node:path";

import { parseJsonc } from "../../../../shared/core/src/index.ts";
import type { Context } from "./context.ts";
import { outOf } from "./lib.ts";

export interface D1Result {
    readonly code: number;
    readonly lines: string[];
}

export interface D1Database {
    readonly worker: string;
    readonly name: string;
    readonly id: string;
    readonly migrations: string;
}

const API = "https://api.cloudflare.com/client/v4";
/** What wrangler and Cloudflare keep in a database besides the schema of the Worker. */
const EXCLUDED = ["d1_migrations", "_cf_KV"];
const LIVE_SCHEMA =
    "SELECT sql FROM sqlite_schema WHERE sql IS NOT NULL AND name NOT LIKE 'sqlite_%' AND name NOT LIKE '_cf_%' AND name <> 'd1_migrations' ORDER BY rowid";

interface WranglerFile {
    readonly d1_databases?: readonly {
        readonly database_name?: string;
        readonly database_id?: string;
        readonly migrations_dir?: string;
    }[];
}

/** The D1 databases the wrangler.jsonc files of `services/*` bind, in the order of their Workers. */
export function d1Databases(services: string): D1Database[] {
    const found: D1Database[] = [];
    if (!existsSync(services)) return found;
    for (const worker of readdirSync(services, { withFileTypes: true })
        .filter((entry) => entry.isDirectory())
        .map((entry) => entry.name)
        .toSorted()) {
        let text: string;
        try {
            text = readFileSync(
                join(services, worker, "wrangler.jsonc"),
                "utf8",
            );
        } catch {
            continue;
        }
        const file = parseJsonc(
            `${worker}/wrangler.jsonc`,
            text,
        ) as WranglerFile;
        for (const binding of file.d1_databases ?? []) {
            found.push({
                worker,
                name: binding.database_name ?? "",
                id: binding.database_id ?? "",
                migrations: join(
                    services,
                    worker,
                    binding.migrations_dir ?? "migrations",
                ),
            });
        }
    }
    return found;
}

interface Answer {
    readonly success?: boolean;
    readonly result?: unknown;
}

async function ask(
    context: Context,
    token: string,
    path: string,
    body?: unknown,
): Promise<unknown> {
    const response = await context.fetch(`${API}${path}`, {
        method: body === undefined ? "GET" : "POST",
        headers: {
            authorization: `Bearer ${token}`,
            "content-type": "application/json",
        },
        ...(body === undefined ? {} : { body: JSON.stringify(body) }),
    });
    const answer = (await response.json()) as Answer;
    if (!response.ok || answer.success === false)
        throw new Error(`the call ${path.split("?")[0] ?? path} was refused`);
    return answer.result;
}

/** The account of the token: the one the environment names, or the only one the token reaches. */
async function accountOf(context: Context, token: string): Promise<string> {
    const named = context.env["CLOUDFLARE_ACCOUNT_ID"] ?? "";
    if (named !== "") return named;
    const accounts = (await ask(context, token, "/accounts")) as {
        id: string;
    }[];
    const only = accounts[0];
    if (accounts.length !== 1 || only === undefined)
        throw new Error("the token does not reach exactly one account");
    return only.id;
}

/** The SQLite file that holds the schema the migrations of a database describe, applied in the order of their names. */
export function replayMigrations(folder: string, file: string): void {
    const database = new DatabaseSync(file);
    try {
        for (const name of readdirSync(folder)
            .filter((n) => n.endsWith(".sql"))
            .toSorted())
            database.exec(readFileSync(join(folder, name), "utf8"));
    } finally {
        database.close();
    }
}

/** The lines of the report of Atlas that name an object and an action (its SQL comments), never the SQL. */
export function actionsOf(diff: string): string[] {
    return diff
        .split("\n")
        .filter((line) => line.startsWith("-- ") && !/foreign-keys/.test(line))
        .map((line) => line.slice(3));
}

export async function checkD1(
    context: Context,
    services: string = join(context.root, "..", "services"),
): Promise<D1Result> {
    const databases = d1Databases(services);
    if (databases.length === 0)
        return { code: 0, lines: ["No D1 database is described here."] };
    const token = context.env["CLOUDFLARE_API_TOKEN"] ?? "";
    if (token === "")
        return { code: 1, lines: ["no token to read the D1 databases"] };
    const work = join(outOf(context), "d1");
    rmSync(work, { recursive: true, force: true });
    mkdirSync(work, { recursive: true });
    const lines: string[] = [];
    let code = 0;
    try {
        const account = await accountOf(context, token);
        for (const database of databases) {
            const label = `d1/${database.name}`;
            const wanted = join(work, `${database.name}.wanted.db`);
            const live = join(work, `${database.name}.live.db`);
            replayMigrations(database.migrations, wanted);
            const answer = (await ask(
                context,
                token,
                `/accounts/${account}/d1/database/${database.id}/query`,
                { sql: LIVE_SCHEMA },
            )) as { results?: { sql: string }[] }[];
            const schema = new DatabaseSync(live);
            try {
                for (const row of answer[0]?.results ?? [])
                    schema.exec(row.sql);
            } finally {
                schema.close();
            }
            const diff = context.exec("atlas", [
                "schema",
                "diff",
                "--from",
                `sqlite://${live}`,
                "--to",
                `sqlite://${wanted}`,
                ...EXCLUDED.flatMap((name) => ["--exclude", name]),
            ]);
            if (diff.status !== 0) {
                code = 1;
                lines.push(`${label}: the comparison failed`);
            } else if (diff.stdout.includes("Schemas are synced")) {
                lines.push(`${label}: the schema is as the migrations say`);
            } else {
                code = 1;
                lines.push(
                    `${label}: the schema differs from the migrations`,
                    ...actionsOf(diff.stdout).map((line) => `  ${line}`),
                );
            }
        }
    } catch (fault) {
        if (!(fault instanceof Error)) throw fault;
        code = 1;
        lines.push(`the D1 databases could not be compared: ${fault.message}`);
    } finally {
        rmSync(work, { recursive: true, force: true });
    }
    return { code, lines };
}
