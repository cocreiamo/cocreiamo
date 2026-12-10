// The backup of the GitHub organization to Cloudflare R2, and the drill that restores it. These were
// the shell tasks `github:export-backup` and `github:check-backup`.
//
// A backup is a folder of archives and a manifest. An archive holds a mirror clone and the JSON of
// github-backup; the manifest says, for each repository, the archive, the number of refs and the
// sha256. What is stored is encrypted with age; the identity that opens it is the founder's.
import { createHash } from "node:crypto";
import {
    existsSync,
    mkdirSync,
    readdirSync,
    readFileSync,
    rmSync,
    statSync,
    writeFileSync,
} from "node:fs";
import { join } from "node:path";

import { capture, FileError, parseJsonText } from "../../../core/src/index.ts";
import { succeeds } from "./run.ts";

export interface BackupEntry {
    readonly repo: string;
    readonly file: string;
    readonly refs: number;
    readonly sha256: string;
    readonly bytes: number;
}

export interface BackupManifest {
    readonly date: string;
    readonly created: string;
    readonly repositories: readonly BackupEntry[];
}

function table(
    file: string,
    field: string,
    value: unknown,
): Record<string, unknown> {
    if (value === null || typeof value !== "object" || Array.isArray(value))
        throw new FileError(file, field, "must be a table");
    return value as Record<string, unknown>;
}

function entryOf(file: string, index: number, value: unknown): BackupEntry {
    const field = `repositories[${String(index)}]`;
    const entry = table(file, field, value);
    const text = (name: string): string => {
        const found = entry[name];
        if (typeof found !== "string")
            throw new FileError(file, `${field}.${name}`, "must be a string");
        return found;
    };
    const count = (name: string): number => {
        const found = entry[name];
        if (typeof found !== "number")
            throw new FileError(file, `${field}.${name}`, "must be a number");
        return found;
    };
    return {
        repo: text("repo"),
        file: text("file"),
        refs: count("refs"),
        sha256: text("sha256"),
        bytes: count("bytes"),
    };
}

/** Reads and validates a manifest; one that is empty or unreadable is a failure of the backup. */
export function readManifest(file: string): BackupManifest {
    const root = table(
        file,
        "",
        parseJsonText(file, readFileSync(file, "utf8")),
    );
    const repositories = root["repositories"];
    if (!Array.isArray(repositories) || repositories.length === 0)
        throw new FileError(file, "repositories", "is empty or missing");
    const { date, created } = root;
    return {
        date: typeof date === "string" ? date : "",
        created: typeof created === "string" ? created : "",
        repositories: repositories.map((entry, index) =>
            entryOf(file, index, entry),
        ),
    };
}

export function sha256Of(file: string): string {
    return createHash("sha256").update(readFileSync(file)).digest("hex");
}

/** The name of the archive of a repository: `owner/name` becomes `owner__name`. */
export function archiveName(fullName: string): string {
    return fullName.replaceAll("/", "__");
}

/** The latest day folder of `aws s3 ls`: the last of the `PRE <day>/` lines in order, or undefined when there is none. */
export function latestPrefix(listing: string): string | undefined {
    const prefixes = listing
        .split("\n")
        .map((line) => line.trim().split(/\s+/))
        .filter((parts) => parts[0] === "PRE" && parts[1] !== undefined)
        .map((parts) => parts[1] ?? "")
        .toSorted();
    return prefixes.at(-1);
}

/** The repositories of the organization that the installation does not reach, sorted. */
export function unreachedRepositories(
    installation: readonly string[],
    organization: readonly string[],
): string[] {
    const reached = new Set(installation);
    return [...new Set(organization)]
        .filter((name) => !reached.has(name))
        .toSorted();
}

/** The `full_name` of every repository in the pages of `gh api --paginate --slurp`; `key` names the list inside a page, when a page is an object. */
export function fullNamesOf(
    source: string,
    pages: unknown,
    key?: string,
): string[] {
    if (!Array.isArray(pages))
        throw new FileError(source, "", "is not a list of pages");
    return pages
        .flatMap((page): unknown[] => {
            if (key === undefined) return Array.isArray(page) ? page : [];
            const list = (page as Record<string, unknown> | null)?.[key];
            return Array.isArray(list) ? list : [];
        })
        .map(
            (repository) =>
                (repository as Record<string, unknown> | null)?.["full_name"],
        )
        .filter((name): name is string => typeof name === "string")
        .toSorted();
}

function* filesBelow(directory: string): Generator<string> {
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
        const path = join(directory, entry.name);
        if (entry.isDirectory()) yield* filesBelow(path);
        else if (entry.isFile()) yield path;
    }
}

/** The files of `directory` that end in `.json` and are not valid JSON, relative to `base`. */
export function invalidJsonFiles(directory: string, base: string): string[] {
    if (!existsSync(directory)) return [];
    const invalid: string[] = [];
    for (const path of filesBelow(directory)) {
        if (!path.endsWith(".json")) continue;
        try {
            JSON.parse(readFileSync(path, "utf8"));
        } catch {
            invalid.push(path.slice(base.length + 1));
        }
    }
    return invalid.toSorted();
}

/** The faults of one repository of the manifest, found by restoring its archive under `work`: sha256, git fsck, number of refs, JSON. */
export function repositoryFaults(
    entry: BackupEntry,
    directory: string,
    work: string,
): string[] {
    const archive = join(directory, entry.file);
    if (!existsSync(archive) || !statSync(archive).isFile())
        return [`${entry.repo}: archive ${entry.file} is missing`];
    if (sha256Of(archive) !== entry.sha256)
        return [`${entry.repo}: sha256 differs from the manifest`];
    const stem = entry.file.replace(/\.tar\.gz$/, "");
    const restore = join(work, "restore", stem);
    mkdirSync(restore, { recursive: true });
    try {
        capture("tar", ["-C", restore, "-xzf", archive]);
        const inner = join(restore, stem);
        const faults: string[] = [];
        if (
            !succeeds("git", [
                "-C",
                join(inner, "mirror.git"),
                "fsck",
                "--full",
                "--no-progress",
            ])
        )
            faults.push(`${entry.repo}: git fsck failed`);
        const found = capture("git", [
            "-C",
            join(inner, "mirror.git"),
            "for-each-ref",
        ])
            .split("\n")
            .filter((line) => line !== "").length;
        if (found !== entry.refs)
            faults.push(
                `${entry.repo}: ${String(found)} refs, the manifest says ${String(entry.refs)}`,
            );
        for (const json of invalidJsonFiles(join(inner, "data"), inner))
            faults.push(`${entry.repo}: ${json} is not valid JSON`);
        return faults;
    } finally {
        rmSync(restore, { recursive: true, force: true });
    }
}

/** Decrypts every `*.age` of `directory` with the identity file, and removes the encrypted file. */
export function decryptAll(directory: string, identityFile: string): void {
    for (const name of readdirSync(directory).toSorted()) {
        if (!name.endsWith(".age")) continue;
        const sealed = join(directory, name);
        capture("age", [
            "-d",
            "-i",
            identityFile,
            "-o",
            sealed.replace(/\.age$/, ""),
            sealed,
        ]);
        rmSync(sealed, { force: true });
    }
}

export function hasEncryptedFiles(directory: string): boolean {
    return readdirSync(directory).some((name) => name.endsWith(".age"));
}

/**
 * The restore drill of a backup folder (already decrypted): every archive of the manifest is restored
 * under `work` and checked. Says what it checks; returns the faults, empty when the backup is complete
 * and restorable.
 */
export function checkBackupFolder(
    directory: string,
    manifest: BackupManifest,
    work: string,
    say: (line: string) => void = console.log,
): string[] {
    const faults: string[] = [];
    for (const entry of manifest.repositories) {
        say(`checking ${entry.repo}`);
        faults.push(...repositoryFaults(entry, directory, work));
    }
    return faults;
}

/** Writes the manifest of a backup. */
export function writeManifest(file: string, manifest: BackupManifest): void {
    writeFileSync(file, `${JSON.stringify(manifest, null, 2)}\n`);
}

export function gitMirrorRefs(mirror: string): number {
    return capture("git", ["-C", mirror, "for-each-ref"])
        .split("\n")
        .filter((line) => line !== "").length;
}
