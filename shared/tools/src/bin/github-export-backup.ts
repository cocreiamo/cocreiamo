// `mise run github:export-backup [-- --dry-run]`
// Backs up every repository the GitHub App installation reaches to Cloudflare R2: a mirror clone, the
// JSON of github-backup, a manifest; checked, then encrypted with age before upload. With --dry-run it
// writes the archives and the manifest but does not upload them.
//
// Needs GH_TOKEN (an installation token) and GITHUB_REPOSITORY_OWNER; to upload, also R2_ACCOUNT_ID,
// R2_ACCESS_KEY_ID, R2_SECRET_ACCESS_KEY, R2_BUCKET and BACKUP_AGE_RECIPIENT. BACKUP_DIR names the
// folder the archives are written to. No value is printed.
import { mkdirSync, mkdtempSync, readdirSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { basename, join } from "node:path";
import { parseArgs } from "node:util";

import {
    capture,
    main,
    parseJsonText,
    requireEnv,
} from "../../../core/src/index.ts";
import {
    archiveName,
    checkBackupFolder,
    fullNamesOf,
    gitMirrorRefs,
    readManifest,
    sha256Of,
    unreachedRepositories,
    writeManifest,
} from "../lib/backup.ts";
import { aws, r2Of } from "../lib/r2.ts";
import { gitTokenEnvironment, statusWithSecretOnFd3 } from "../lib/run.ts";
import type { BackupEntry } from "../lib/backup.ts";
import { statSync } from "node:fs";

await main(async () => {
    const { values } = parseArgs({
        options: { "dry-run": { type: "boolean", default: false } },
    });
    const dryRun = values["dry-run"];
    const { GH_TOKEN: token } = requireEnv(["GH_TOKEN"]);
    const upload = dryRun
        ? undefined
        : {
              r2: r2Of(
                  requireEnv([
                      "R2_ACCOUNT_ID",
                      "R2_ACCESS_KEY_ID",
                      "R2_SECRET_ACCESS_KEY",
                      "R2_BUCKET",
                  ]),
              ),
              recipient: requireEnv(["BACKUP_AGE_RECIPIENT"])
                  .BACKUP_AGE_RECIPIENT,
          };
    const day = new Date().toISOString().slice(0, 10);
    const out =
        process.env["BACKUP_DIR"] || mkdtempSync(join(tmpdir(), "backup-out-"));
    const work = mkdtempSync(join(tmpdir(), "backup-work-"));
    mkdirSync(out, { recursive: true });
    // The token reaches git through the environment of this process's children only: never a file,
    // never a command line, never a URL.
    const env = gitTokenEnvironment(token);
    try {
        const gh = (args: string[]): unknown =>
            parseJsonText(`gh ${args.join(" ")}`, capture("gh", args, { env }));
        const repositories = fullNamesOf(
            "/installation/repositories",
            gh(["api", "--paginate", "--slurp", "/installation/repositories"]),
            "repositories",
        );
        if (repositories.length === 0)
            throw new Error("the installation reaches no repository");

        // The backup covers every repository of the organization: one the installation does not reach
        // fails the run, so a repository is never missing unseen.
        const organization = requireEnv([
            "GITHUB_REPOSITORY_OWNER",
        ]).GITHUB_REPOSITORY_OWNER;
        const missing = unreachedRepositories(
            repositories,
            fullNamesOf(
                "orgs repositories",
                gh([
                    "api",
                    "--paginate",
                    "--slurp",
                    `/orgs/${organization}/repos?per_page=100`,
                ]),
            ),
        );
        if (missing.length > 0)
            throw new Error(
                `the installation does not reach these repositories of the organization:\n${missing.join("\n")}`,
            );

        const entries: BackupEntry[] = [];
        for (const full of repositories) {
            const name = archiveName(full);
            console.log(`backing up ${full}`);
            const dir = join(work, name);
            mkdirSync(join(dir, "data"), { recursive: true });
            capture(
                "git",
                [
                    "clone",
                    "--quiet",
                    "--mirror",
                    `https://github.com/${full}.git`,
                    join(dir, "mirror.git"),
                ],
                { env },
            );
            const refs = gitMirrorRefs(join(dir, "mirror.git"));
            // The maintained tool github-backup writes the JSON. Its own cloning is not asked for (no
            // --repositories, no --all): it would put the token in the URL and in the config of the
            // clone. --as-app, because an installation token cannot read the authenticated user (a 401
            // on /user, the run of 2026-12-08); the tool refuses --token-from-gh with it, so the token
            // reaches it on a file descriptor: never a file on disk, never the command line.
            const [owner = "", repository = ""] = full.split("/");
            const status = await statusWithSecretOnFd3(
                "github-backup",
                [
                    owner,
                    "--organization",
                    "--repository",
                    repository,
                    "--token",
                    "file:///dev/fd/3",
                    "--as-app",
                    "--quiet",
                    "--output-directory",
                    join(dir, "data"),
                    "--issues",
                    "--issue-comments",
                    "--issue-events",
                    "--pulls",
                    "--pull-comments",
                    "--pull-reviews",
                    "--labels",
                    "--milestones",
                    "--releases",
                ],
                token,
                { env },
            );
            if (status !== 0)
                throw new Error(
                    `github-backup failed with ${String(status)} for ${full}`,
                );
            const archive = join(out, `${name}.tar.gz`);
            capture("tar", ["-C", work, "-czf", archive, name]);
            rmSync(dir, { recursive: true, force: true });
            entries.push({
                repo: full,
                file: `${name}.tar.gz`,
                refs,
                sha256: sha256Of(archive),
                bytes: statSync(archive).size,
            });
        }

        writeManifest(join(out, "manifest.json"), {
            date: day,
            created: new Date().toISOString().replace(/\.\d+Z$/, "Z"),
            repositories: entries,
        });
        console.log(`wrote ${String(entries.length)} archives to ${out}`);
        if (upload === undefined) return;

        // The restore drill runs here, on the plaintext: the runner never holds the key that decrypts,
        // which only the founder keeps.
        const faults = checkBackupFolder(
            out,
            readManifest(join(out, "manifest.json")),
            work,
        );
        for (const fault of faults) console.error(`FAULT: ${fault}`);
        if (faults.length > 0)
            throw new Error(`${String(faults.length)} fault(s) in the backup`);

        const sealed = join(work, "sealed");
        mkdirSync(sealed);
        for (const name of readdirSync(out))
            capture("age", [
                "-r",
                upload.recipient,
                "-o",
                join(sealed, `${basename(name)}.age`),
                join(out, name),
            ]);
        aws(upload.r2, [
            "cp",
            sealed,
            `s3://${upload.r2.bucket}/github/${day}/`,
            "--recursive",
            "--only-show-errors",
        ]);
        const expected = readdirSync(sealed).length;
        const stored = aws(upload.r2, [
            "ls",
            `s3://${upload.r2.bucket}/github/${day}/`,
        ])
            .split("\n")
            .filter((line) => line.endsWith(".age")).length;
        if (stored !== expected)
            throw new Error(
                `uploaded ${String(expected)} files, the bucket holds ${String(stored)}`,
            );
        console.log(
            `uploaded ${String(expected)} encrypted files to github/${day}/`,
        );
    } finally {
        rmSync(work, { recursive: true, force: true });
    }
});
