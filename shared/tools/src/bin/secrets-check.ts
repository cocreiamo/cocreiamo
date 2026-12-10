// secrets-check: scans the whole history, every ref the clone holds, for committed secrets; fails on a
// finding, a shallow clone or an unreadable history. A found secret is revoked at its source first
// (skills/using-security-scanners/SKILL.md, rule 6). The scanner redacts every value.
import { capture, main, stream } from "../../../core/src/index.ts";

await main(() => {
    const directory = process.argv[2] ?? ".";
    if (
        capture("git", [
            "-C",
            directory,
            "rev-parse",
            "--is-shallow-repository",
        ]).trim() !== "false"
    )
        throw new Error(
            "secrets:check: the clone is shallow; fetch the whole history (fetch-depth: 0) and run again",
        );
    if (
        capture("git", [
            "-C",
            directory,
            "rev-list",
            "--all",
            "--max-count=1",
        ]).trim() === ""
    )
        throw new Error(
            "secrets:check: the history is empty; nothing was scanned",
        );
    stream("gitleaks", ["git", "--no-banner", "--redact", directory]);
});
