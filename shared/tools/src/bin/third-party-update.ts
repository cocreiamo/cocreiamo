// `mise run third_party:update [-- --check | <name>...]`
// With no name (or --check): compares the forks of shared/facts/third-party.cue with every METADATA.toml of
// third_party/. With names: refreshes each snapshot from its fork with Copybara and rewrites its METADATA.toml;
// the pull request that carries the files is opened by the caller, one per fork.
import { facts, main } from "../../../core/src/index.ts";
import { commandRunner } from "../../../core/src/process.ts";
import {
    metadataFaults,
    readMetadata,
    refresh,
} from "../lib/third-party-update.ts";
import { repositoryRoot } from "../lib/mirror.ts";

await main(() => {
    const names = process.argv.slice(2).filter((a) => !a.startsWith("--"));
    const root = repositoryRoot();
    if (process.argv.includes("--check") || names.length === 0) {
        const faults = metadataFaults(
            facts.thirdParty,
            facts.thirdPartyOrganization,
            readMetadata(root),
        );
        for (const fault of faults)
            console.error(`third_party:update: ${fault}`);
        process.exitCode = faults.length === 0 ? 0 : 1;
        return;
    }
    const today = new Date().toISOString().slice(0, 10);
    for (const name of names) {
        refresh(
            { runner: commandRunner, root, snapshots: facts.thirdParty, today },
            name,
        );
        console.log(`refreshed third_party/${name}`);
    }
});
