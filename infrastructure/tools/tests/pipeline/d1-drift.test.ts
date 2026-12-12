// The schema of each D1 database is compared with what its migrations describe, and a difference is named without a value.
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";

import { expect } from "vitest";

import {
    actionsOf,
    checkD1,
    d1Databases,
} from "../../src/pipeline/d1-drift.ts";
import { fake, MARKER, variant } from "./support.ts";

const MIGRATION =
    "CREATE TABLE events (host TEXT NOT NULL, at INTEGER NOT NULL);";
const WRANGLER = `{
    // comments and trailing commas are what wrangler reads
    "name": "status",
    "d1_databases": [
        { "binding": "DB", "database_name": "status", "database_id": "id-1", "migrations_dir": "migrations", },
    ],
}`;

function run(diff: { status: number; stdout: string }, liveSql = MIGRATION) {
    const f = fake({
        env: {
            CLOUDFLARE_API_TOKEN: "token",
            CLOUDFLARE_ACCOUNT_ID: "account",
        },
        respond: (call) => (call.program === "atlas" ? diff : undefined),
        answer: () => ({
            body: { success: true, result: [{ results: [{ sql: liveSql }] }] },
        }),
    });
    const services = join(f.root, "services");
    for (const [name, text] of [
        ["status/wrangler.jsonc", WRANGLER],
        ["status/migrations/0001_initial.sql", MIGRATION],
        ["sites/wrangler.jsonc", "{}"],
    ] as const) {
        mkdirSync(dirname(join(services, name)), { recursive: true });
        writeFileSync(join(services, name), text);
    }
    return { f, result: checkD1(f.context, services) };
}

variant(
    "test_d1_schemas_are_compared_with_their_migrations",
    async () => {
        const { f, result } = run({
            status: 0,
            stdout: "Schemas are synced, no changes to be made.\n",
        });
        const { code, lines } = await result;
        expect(code).toBe(0);
        expect(lines).toEqual([
            "d1/status: the schema is as the migrations say",
        ]);
        const atlas = f.callsOf("atlas")[0] ?? "";
        expect(atlas).toContain("schema diff --from sqlite://");
        expect(atlas).toContain("--exclude d1_migrations");
        expect(f.fetched[0]?.url).toBe(
            "https://api.cloudflare.com/client/v4/accounts/account/d1/database/id-1/query",
        );
    },
    async () => {
        const { result } = run({
            status: 0,
            stdout: `-- Disable the enforcement of foreign-keys constraints\nPRAGMA foreign_keys = off;\n-- Drop "extra" table\nDROP TABLE \`extra\`;\n`,
        });
        const { code, lines } = await result;
        expect(code).toBe(1);
        expect(lines).toEqual([
            "d1/status: the schema differs from the migrations",
            '  Drop "extra" table',
        ]);
    },
);

variant(
    "test_d1_schemas_are_compared_with_their_migrations_a_difference_shows_no_value",
    async () => {
        const diff = `-- Add column "${"x"}" to table: "events"\nALTER TABLE \`events\` ADD COLUMN \`x\` text DEFAULT '${MARKER}';\n`;
        const { f, result } = run({ status: 0, stdout: diff });
        const { lines } = await result;
        expect([...lines, ...f.printed, ...f.errors].join("\n")).not.toContain(
            MARKER,
        );
        expect(actionsOf(diff)).toEqual(['Add column "x" to table: "events"']);
    },
    async () => {
        const { result } = run({ status: 1, stdout: "" });
        const { code, lines } = await result;
        expect(code).toBe(1);
        expect(lines).toEqual(["d1/status: the comparison failed"]);
    },
);

variant(
    "test_d1_schemas_are_compared_with_their_migrations_the_bindings_are_read_from_the_workers",
    () => {
        const f = fake();
        mkdirSync(join(f.root, "services/status"), { recursive: true });
        writeFileSync(join(f.root, "services/status/wrangler.jsonc"), WRANGLER);
        expect(d1Databases(join(f.root, "services"))).toEqual([
            {
                worker: "status",
                name: "status",
                id: "id-1",
                migrations: join(f.root, "services/status/migrations"),
            },
        ]);
    },
    async () => {
        const f = fake({ env: {} });
        const result = await checkD1(f.context, join(f.root, "none"));
        expect(result.code).toBe(0);
        const g = fake({ env: {} });
        mkdirSync(join(g.root, "services/status"), { recursive: true });
        writeFileSync(join(g.root, "services/status/wrangler.jsonc"), WRANGLER);
        expect((await checkD1(g.context, join(g.root, "services"))).code).toBe(
            1,
        );
    },
);
