// Compares every GitHub App and installation of the organization with its file in apps/ (ADR-0018, R48).
//
// Prints one line per difference and fails when there is one. An App of the organization is compared
// with its file, and so is what each installation was granted; for an App owned by someone else (a
// file with "owner"), only the installation. Reads with the identity that plans; no App's key is used.
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

import { parseJsonText } from "../../../../shared/core/src/index.ts";
import { type Context, finish } from "./context.ts";
import { githubToken } from "./lib.ts";

export const ORGANIZATION = "cocreiamo";

export interface AppsResult {
    readonly code: number;
    readonly lines: string[];
}

type Json = Record<string, unknown>;

export interface AppFile extends Json {
    readonly installed?: boolean;
    readonly owner?: string | null;
    readonly name?: string;
    readonly description?: string;
    readonly default_permissions?: Json;
    readonly default_events?: readonly string[];
}

interface Installation extends Json {
    readonly app_slug?: string;
    readonly permissions?: Json;
    readonly events?: readonly string[];
}

const same = (a: unknown, b: unknown): boolean =>
    JSON.stringify(a) === JSON.stringify(b);

/** A mapping with its keys in order, so two of them compare as the platform's own sorted JSON does. */
export const sortedKeys = (value: Json | undefined): Json =>
    Object.fromEntries(
        Object.entries(value ?? {}).toSorted(([a], [b]) =>
            a < b ? -1 : a > b ? 1 : 0,
        ),
    );

const sortedList = (value: readonly string[] | undefined): string[] =>
    [...(value ?? [])].toSorted();

/**
 * One line per difference between the files, the installations of the organization and the Apps
 * themselves. `app` gives what the platform says of an App by its slug.
 */
export function appDifferences(
    files: Readonly<Record<string, AppFile>>,
    installations: readonly Installation[],
    app: (slug: string) => Json,
): string[] {
    const lines: string[] = [];
    for (const [slug, file] of Object.entries(files)) {
        const name = `apps/${slug}.json`;
        const installation = installations.find((i) => i.app_slug === slug);
        // An App the file declares not installed ("installed": false) has no installation to
        // compare; one that is installed all the same differs.
        if (file.installed === false) {
            if (installation !== undefined)
                lines.push(
                    `${name}: installed in the organization, but the file says it is not`,
                );
        } else if (installation === undefined) {
            lines.push(`${name}: no installation in the organization`);
        } else {
            if (
                !same(
                    sortedKeys(installation.permissions),
                    sortedKeys(file.default_permissions),
                )
            )
                lines.push(
                    `${name}: the installation was granted other permissions (a change not accepted, or not in the file)`,
                );
            if (
                !same(
                    sortedList(installation.events),
                    sortedList(file.default_events),
                )
            )
                lines.push(`${name}: the installation receives other events`);
        }
        if (
            file.owner === undefined ||
            file.owner === null ||
            file.owner === ""
        ) {
            const platform = app(slug);
            for (const field of ["name", "description"] as const) {
                if ((platform[field] ?? null) !== (file[field] ?? null))
                    lines.push(`${name}: the App has another ${field}`);
            }
            if (
                !same(
                    sortedKeys(platform["permissions"] as Json),
                    sortedKeys(file.default_permissions),
                )
            )
                lines.push(`${name}: the App asks for other permissions`);
            if (
                !same(
                    sortedList(platform["events"] as string[]),
                    sortedList(file.default_events),
                )
            )
                lines.push(`${name}: the App subscribes to other events`);
        }
    }
    for (const installation of installations) {
        const slug = installation.app_slug;
        if (slug !== undefined && !(slug in files))
            lines.push(
                `apps/${slug}.json: installed in the organization, but no file describes it`,
            );
    }
    return lines;
}

export async function checkApps(context: Context): Promise<AppsResult> {
    const directory = join(context.root, "apps");
    // A tree without apps/ (the throwaway tree of the tests) has nothing to compare.
    if (!existsSync(directory))
        return { code: 0, lines: ["No App is described here."] };
    await githubToken(context);
    const listed = context.exec(
        "gh",
        [
            "api",
            "--paginate",
            `orgs/${ORGANIZATION}/installations`,
            "--jq",
            ".installations[]",
        ],
        { cwd: context.root },
    );
    if (listed.status !== 0)
        return {
            code: listed.status,
            lines: ["the installations could not be read"],
        };
    const installations = listed.stdout
        .split("\n")
        .filter((line) => line.trim() !== "")
        .map((line) => parseJsonText("installations", line) as Installation);
    const files: Record<string, AppFile> = {};
    for (const name of readdirSync(directory)
        .filter((n) => n.endsWith(".json"))
        .toSorted()) {
        const path = join(directory, name);
        files[name.replace(/\.json$/, "")] = parseJsonText(
            path,
            readFileSync(path, "utf8"),
        ) as AppFile;
    }
    const lines = appDifferences(files, installations, (slug) => {
        const shown = context.exec("gh", ["api", `apps/${slug}`], {
            cwd: context.root,
        });
        return shown.status === 0 && shown.stdout.trim() !== ""
            ? (parseJsonText(`apps/${slug}`, shown.stdout) as Json)
            : {};
    });
    if (lines.length === 0)
        return {
            code: 0,
            lines: ["Every App and installation matches its file in apps/."],
        };
    return { code: 1, lines };
}

export function apps(context: Context): Promise<number> {
    return finish(context, async () => {
        const result = await checkApps(context);
        for (const line of result.lines) context.out(line);
        return result.code;
    });
}
