// The guard checks of the workflows: what no workflow may do, and what an agent workflow must do.
// Each check runs on the workflows of this repository (tests/tree/workflow-guards.test.ts) and finds
// nothing; its companion hands it a deliberately wrong workflow and expects the fault to be named.
import { expect } from "vitest";

import { verifies } from "../../core/src/testing.ts";
import { resolve } from "node:path";

import {
    allowedPatterns,
    checkDirectory,
    faultsOf,
    heartbeatTableFaults,
    type GuardName,
} from "../src/lib/workflow-guards.ts";

const ROOT = resolve(import.meta.dirname, "..", "..", "..");

export const GOOD = `name: Good
on:
  push:
permissions:
  contents: read
defaults:
  run:
    shell: bash
jobs:
  build:
    runs-on: ubuntu-24.04
    timeout-minutes: 5
    permissions:
      contents: read
    steps:
      - env:
          TITLE: \${{ github.event.head_commit.message }}
        run: echo "$TITLE"
`;
export const GOOD_AGENT = `name: Agent
on:
  workflow_dispatch:
permissions: {}
defaults:
  run:
    shell: bash
jobs:
  write:
    if: vars.AGENTS_ENABLED == 'true'
    runs-on: ubuntu-24.04
    timeout-minutes: 30
    environment: writer
    permissions:
      contents: read
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: \${{ github.event.repository.default_branch }}
          persist-credentials: false
      - env:
          TASK: \${{ inputs.task }}
        run: echo "$TASK"
`;

export function holds(guard: GuardName): void {
    expect(faultsOf(guard, "good.yml", GOOD)).toEqual([]);
    expect(faultsOf(guard, "agent-good.yml", GOOD_AGENT)).toEqual([]);
}
const wrong = (
    guard: GuardName | "allowedActions",
    name: string,
    text: string,
    patterns?: readonly string[],
): void => {
    expect(faultsOf(guard, name, text, patterns).length, text).toBeGreaterThan(
        0,
    );
};
const right = (guard: GuardName, name: string, text: string): void => {
    expect(faultsOf(guard, name, text)).toEqual([]);
};

verifies(
    "everyWorkflowStepRunsBashWithPipefail",
    () => holds("shell"),
    () => {
        const defaults = "defaults:\n  run:\n    shell: bash\n";
        expect(GOOD).toContain(defaults);
        wrong("shell", "bad.yml", GOOD.replace(defaults, ""));
        for (const shell of ["sh", "bash -e {0}", "pwsh"]) {
            wrong(
                "shell",
                "bad.yml",
                GOOD.replace(
                    "      - env:",
                    `      - shell: ${shell}\n        env:`,
                ),
            );
            wrong(
                "shell",
                "bad.yml",
                GOOD.replace(
                    "    steps:",
                    `    defaults:\n      run:\n        shell: ${shell}\n    steps:`,
                ),
            );
        }
        right(
            "shell",
            "good.yml",
            GOOD.replace(
                "      - env:",
                "      - shell: bash --noprofile --norc -eo pipefail {0}\n        env:",
            ),
        );
    },
);

verifies(
    "agentJobsNeverCheckOutPullRequestCode",
    () => holds("agentCheckout"),
    () => {
        const branch = "${{ github.event.repository.default_branch }}";
        const head = GOOD_AGENT.replace(
            branch,
            "${{ github.event.pull_request.head.sha }}",
        );
        wrong("agentCheckout", "agent-bad.yml", head);
        wrong(
            "agentCheckout",
            "agent-bad.yml",
            GOOD_AGENT.replace(`ref: ${branch}`, "repository: someone/fork"),
        );
        wrong(
            "agentCheckout",
            "agent-bad.yml",
            GOOD_AGENT.replace("  workflow_dispatch:\n", "  pull_request:\n"),
        );
        const secret = GOOD_AGENT.replace(
            "    environment: writer\n",
            "",
        ).replace(
            "      - env:\n          TASK",
            "      - env:\n          KEY: ${{ secrets.AGENT_KEY }}\n          TASK",
        );
        wrong(
            "agentCheckout",
            "agent-bad.yml",
            secret.replace("default_branch", "head_ref"),
        );
        right("agentCheckout", "bad.yml", head);
        const afterChecks = GOOD_AGENT.replace(
            "  workflow_dispatch:\n",
            "  workflow_run:\n    workflows: [ci]\n    types: [completed]\n",
        );
        right("agentCheckout", "agent-review.yml", afterChecks);
        wrong(
            "agentCheckout",
            "agent-review.yml",
            afterChecks.replace(
                branch,
                "${{ github.event.workflow_run.head_sha }}",
            ),
        );
    },
);

verifies(
    "agentJobsReadKillSwitch",
    () => holds("killSwitch"),
    () => {
        wrong(
            "killSwitch",
            "agent-bad.yml",
            GOOD_AGENT.replace("    if: vars.AGENTS_ENABLED == 'true'\n", ""),
        );
        wrong(
            "killSwitch",
            "agent-bad.yml",
            GOOD_AGENT.replace("'true'", "'false'"),
        );
        right(
            "killSwitch",
            "bad.yml",
            GOOD_AGENT.replace("    if: vars.AGENTS_ENABLED == 'true'\n", ""),
        );
    },
);

verifies(
    "workflowsRunOnStandardHostedRunners",
    () => holds("hostedRunner"),
    () => {
        for (const runner of [
            "ubuntu-latest-16-cores",
            "self-hosted",
            "${{ matrix.os }}",
        ])
            wrong(
                "hostedRunner",
                "bad.yml",
                GOOD.replace("runs-on: ubuntu-24.04", `runs-on: ${runner}`),
            );
        wrong(
            "hostedRunner",
            "bad.yml",
            GOOD.replace("    runs-on: ubuntu-24.04\n", ""),
        );
    },
);

export const REQUIRED = `name: Checks
on:
  pull_request:
  merge_group:
permissions: {}
jobs:
  required:
    if: always()
    needs: [build]
    runs-on: ubuntu-24.04
    timeout-minutes: 5
    permissions: {}
    steps:
      - run: "true"
`;

verifies(
    "requiredChecksRunInTheMergeQueueAndAreNeverSkipped",
    () => {
        holds("mergeQueue");
        right("mergeQueue", "checks.yml", REQUIRED);
    },
    () => {
        for (const bad of [
            REQUIRED.replace("  merge_group:\n", ""),
            REQUIRED.replace("  pull_request:\n", ""),
            REQUIRED.replace("    if: always()\n", ""),
            REQUIRED.replace("if: always()", "if: success()"),
        ])
            wrong("mergeQueue", "checks.yml", bad);
    },
);

const HARDEN =
    "      - uses: step-security/harden-runner@a0aec960f8e7f7f2a0335a089fb53d28a4bedeab # v2.24.0\n        with:\n          egress-policy: audit\n";
const HARDENED = GOOD.replace("    steps:\n", `    steps:\n${HARDEN}`);

verifies(
    "everyJobHardensItsRunnerFirst",
    () => {
        right("hardenedRunner", "good.yml", HARDENED);
        right(
            "hardenedRunner",
            "good.yml",
            "name: Caller\non:\n  push:\njobs:\n  build:\n    uses: ./.github/workflows/x.yml\n",
        );
    },
    () => {
        wrong("hardenedRunner", "bad.yml", GOOD);
        wrong(
            "hardenedRunner",
            "bad.yml",
            GOOD.replace(
                "    steps:\n",
                `    steps:\n      - run: echo hello\n${HARDEN}`,
            ),
        );
        wrong(
            "hardenedRunner",
            "bad.yml",
            HARDENED.replace(
                "          egress-policy: audit\n",
                "          disable-sudo: true\n",
            ),
        );
    },
);

const LISTED = [
    "jdx/mise-action@*",
    "google/osv-scanner-action/osv-scanner-action@*",
    "step-security/harden-runner@*",
];
const TF =
    'patterns_allowed = [\n  "a/b@*",\n  "c/d/e@*",\n]\nother = ["x/y@*"]\n';

verifies(
    "everyActionIsOnTheOrganizationsAllowedList",
    () => {
        const ours =
            HARDENED +
            "      - uses: jdx/mise-action@3277a0f272901982804abc53abd93520db809be4 # v5.4.0\n" +
            "      - uses: google/osv-scanner-action/osv-scanner-action@32d3cd48 # v2.7.1\n" +
            "      - uses: actions/checkout@3d3c42e5 # v7.0.1\n" +
            "      - uses: ./local\n";
        expect(faultsOf("allowedActions", "good.yml", ours, LISTED)).toEqual(
            [],
        );
        expect(allowedPatterns(TF)).toEqual(["a/b@*", "c/d/e@*"]);
    },
    () => {
        const faults = faultsOf(
            "allowedActions",
            "bad.yml",
            `${HARDENED}      - uses: someone/else@0123456789abcdef # v1\n`,
            LISTED,
        );
        expect(faults).toHaveLength(1);
        expect(faults[0]).toContain("someone/else");
        expect(faults[0]).toContain("patterns_allowed");
        wrong(
            "allowedActions",
            "bad.yml",
            `${HARDENED}      - uses: google/osv-scanner-action@0123456789abcdef # v1\n`,
            LISTED,
        );
    },
);

verifies(
    "parsersAreFuzzedOnChangeAndWeekly",
    () => {
        holds("killSwitch");
    },
    () => {
        // Any text is either read or reported as unreadable, and nothing else may escape (the fuzz target of the old Python reader).
        for (const blob of [
            "",
            "- - -",
            "a:\n  - b:\n -c",
            "{[",
            "|\n",
            "? x",
            "a: |\n",
            "\u0000[{:- #'\"\t",
        ])
            expect(() => faultsOf(null, "fuzz.yml", blob, [])).not.toThrow();
        expect(faultsOf(null, "bad.yml", "- a\n- b\n")[0]).toContain(
            "cannot be read",
        );
        for (let at = 0; at < GOOD.length; at += 17) {
            expect(() =>
                faultsOf(null, "fuzz.yml", GOOD.slice(0, at), []),
            ).not.toThrow();
            expect(() =>
                faultsOf(
                    null,
                    "fuzz.yml",
                    `${GOOD.slice(0, at)}\u0000[{:- #'"\t${GOOD.slice(at + 1)}`,
                    [],
                ),
            ).not.toThrow();
        }
    },
);

const SCHEDULED = `name: Nightly
on:
  schedule:
    - cron: "17 4 * * *"
permissions: {}
jobs:
  check:
    runs-on: ubuntu-24.04
    timeout-minutes: 5
    permissions:
      contents: read
    steps:
      - run: echo hello
  other:
    runs-on: ubuntu-24.04
    timeout-minutes: 5
    permissions:
      contents: read
    steps:
      - run: echo hello
  heartbeat:
    needs: [check, other]
    if: \${{ always() && github.event_name == 'schedule' && contains(needs.*.result, 'success') && !contains(needs.*.result, 'failure') && !contains(needs.*.result, 'cancelled') }}
    permissions:
      contents: read
    uses: ./.github/workflows/heartbeat.yml
    with:
      check: nightly
    secrets: inherit
  failed-run:
    needs: [check, other, heartbeat]
    if: \${{ always() && github.event_name == 'schedule' && contains(needs.*.result, 'failure') }}
    permissions:
      actions: read
      contents: read
      pull-requests: read
    uses: ./.github/workflows/scheduled-failure.yml
    secrets: inherit
`;
const without = (text: string, job: string): string =>
    text.replace(new RegExp(`  ${job}:\\n(?:    .*\\n|      .*\\n)+`), "");

verifies(
    "aFailedScheduledRunOpensOrUpdatesOneWorkRecord",
    () => {
        expect(faultsOf("scheduledFailure", "nightly.yml", SCHEDULED)).toEqual(
            [],
        );
        holds("scheduledFailure");
        expect(checkDirectory(ROOT, "scheduledFailure")).toEqual([]);
    },
    () => {
        wrong(
            "scheduledFailure",
            "nightly.yml",
            without(SCHEDULED, "failed-run"),
        );
        for (const broken of [
            SCHEDULED.replace(
                "needs: [check, other, heartbeat]",
                "needs: [check]",
            ),
            SCHEDULED.replaceAll("always() && ", ""),
            SCHEDULED.replaceAll("github.event_name == 'schedule' && ", ""),
            SCHEDULED.replace(
                "contains(needs.*.result, 'failure') }}",
                "true }}",
            ),
            SCHEDULED.replace("scheduled-failure.yml", "something-else.yml"),
        ])
            wrong("scheduledFailure", "nightly.yml", broken);
    },
);

verifies(
    "everyScheduledWorkflowTellsAHeartbeat",
    () => {
        expect(
            faultsOf("scheduledHeartbeat", "nightly.yml", SCHEDULED),
        ).toEqual([]);
        holds("scheduledHeartbeat");
        expect(checkDirectory(ROOT, "scheduledHeartbeat")).toEqual([]);
        expect(
            heartbeatTableFaults("nightly.yml", SCHEDULED, {
                nightly: { schedule: "17 4 * * *" },
            }),
        ).toEqual([]);
    },
    () => {
        wrong(
            "scheduledHeartbeat",
            "nightly.yml",
            without(SCHEDULED, "heartbeat"),
        );
        for (const broken of [
            SCHEDULED.replace(
                "needs: [check, other]\n    if",
                "needs: [check]\n    if",
            ),
            SCHEDULED.replaceAll("always() && ", ""),
            SCHEDULED.replaceAll("github.event_name == 'schedule' && ", ""),
            SCHEDULED.replace("contains(needs.*.result, 'success') && ", ""),
            SCHEDULED.replace("!contains(needs.*.result, 'failure') && ", ""),
            SCHEDULED.replace("check: nightly", "check: other"),
            SCHEDULED.replace("heartbeat.yml", "something-else.yml"),
        ])
            wrong("scheduledHeartbeat", "nightly.yml", broken);
        expect(
            heartbeatTableFaults("nightly.yml", SCHEDULED, {
                nightly: { schedule: "18 4 * * *" },
            }),
        ).toHaveLength(1);
        expect(heartbeatTableFaults("unknown.yml", SCHEDULED, {})).toHaveLength(
            1,
        );
    },
);

const QUEUED = `name: Auto-merge
on:
  pull_request:
permissions: {}
jobs:
  enable:
    if: github.event.pull_request.draft == false && github.event.pull_request.head.repo.full_name == github.repository && github.event.pull_request.user.login != 'renovate[bot]' && !startsWith(github.event.pull_request.head.ref, 'renovate/') && !contains(github.event.pull_request.labels.*.name, 'hold')
    runs-on: ubuntu-24.04
    timeout-minutes: 5
    permissions:
      contents: write
    steps:
      - uses: peter-evans/enable-pull-request-automerge@a660677d5469627102a1c1e11409dd063606628d # v3.0.0
`;

verifies(
    "everyPullRequestIsQueuedByDefaultUnlessHeld",
    () => {
        holds("autoMerge");
        right("autoMerge", "auto-merge.yml", QUEUED);
    },
    () => {
        for (const condition of [
            "github.event.pull_request.draft == false && ",
            "github.event.pull_request.head.repo.full_name == github.repository && ",
            "github.event.pull_request.user.login != 'renovate[bot]' && ",
            "!startsWith(github.event.pull_request.head.ref, 'renovate/') && ",
            " && !contains(github.event.pull_request.labels.*.name, 'hold')",
        ])
            wrong("autoMerge", "auto-merge.yml", QUEUED.replace(condition, ""));
    },
);
