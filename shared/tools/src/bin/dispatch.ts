// `mise run factory:dispatch -- on | off | once | loop`
//   on     turn the dispatcher on (the mark `.cache/factory/on`); it is off by default
//   off    turn it off: the kill switch is set and no agent is started
//   once   read the state of the observer once, start the agents it calls for, and end
//   loop   do that every `poll_seconds` of the policy until turned off or interrupted
// Reads `policy/factory.toml` and the state file of the observer (`agents:observe`, which the agent
// keeps by `AGENTS_GH_CACHE`, else `.cache/gh/state.json`). It reads nothing else and never the
// platform; it prints event ids and pids, never an environment or a credential. Agents of one event
// are started at most once; the ledger is `.cache/factory/handled.json`, their logs `.cache/factory/logs/`.
import { resolve } from "node:path";

import { main } from "../../../core/src/index.ts";
import {
    killSwitchSet,
    loadPolicy,
    readObserverState,
    tick,
    turnOff,
    turnOn,
} from "../lib/dispatcher.ts";

const shared = resolve(import.meta.dirname, "..", "..", "..");
const cache =
    process.env["FACTORY_CACHE"] || resolve(shared, ".cache", "factory");
const stateFile = resolve(
    process.env["AGENTS_GH_CACHE"] || resolve(shared, ".cache", "gh"),
    "state.json",
);

await main(async () => {
    const [command, ...rest] = process.argv.slice(2);
    if (
        rest.length > 0 ||
        (command !== "on" &&
            command !== "off" &&
            command !== "once" &&
            command !== "loop")
    ) {
        console.log(
            "usage: mise run factory:dispatch -- on | off | once | loop",
        );
        process.exitCode = 2;
        return;
    }
    if (command === "on") {
        turnOn(cache);
        console.log(
            "the dispatcher is on: it starts agents until it is turned off",
        );
        return;
    }
    if (command === "off") {
        turnOff(cache);
        console.log("the dispatcher is off: no agent will be started");
        return;
    }
    const policy = loadPolicy(resolve(shared, "policy", "factory.toml"));
    for (;;) {
        if (killSwitchSet(cache)) {
            console.log(
                "the kill switch is set (`factory:dispatch -- on` turns it off)",
            );
            if (command === "loop") return;
        } else {
            tick(policy, readObserverState(stateFile), cache);
        }
        if (command === "once") return;
        await new Promise((done) =>
            setTimeout(done, policy.local.poll_seconds * 1000),
        );
    }
});
