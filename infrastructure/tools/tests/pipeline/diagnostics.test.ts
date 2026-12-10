// What a failed run says: the summary, the address and the place of each error, and never its detail.
import { expect } from "vitest";

import { diagnostics, render } from "../../src/pipeline/diagnostics.ts";
import { findings } from "../../src/pipeline/leak-check.ts";
import { MARKER, variant } from "./support.ts";

const FAILED_LOG = `[source-control] Initializing the backend...
[source-control] ╷
[source-control] │ Error: PUT https://api.example.invalid/environments: 403 Resource not accessible
[source-control] │
[source-control] │   with github_repository_environment.updates,
[source-control] │   on environments.tf line 38, in resource "github_repository_environment" "updates":
[source-control] │   38: resource "github_repository_environment" "updates" {
[source-control] │
[source-control] │ the detail holds ${MARKER} and ::add-mask::x
[source-control] ╵
`;

variant(
    "test_a_failed_unit_says_why_without_the_detail",
    () => {
        const found = diagnostics(FAILED_LOG.split("\n"));
        expect(found.map(([unit, kind]) => [unit, kind])).toEqual([
            ["source-control", "error"],
            ["source-control", "at"],
            ["source-control", "in"],
        ]);
        const text = render(found, [], () => [], ["source-control"]).join("\n");
        expect(text).toContain("failed: source-control");
        expect(text).toContain("403 Resource not accessible");
        expect(text).toContain("github_repository_environment.updates");
        expect(text).toContain("environments.tf line 38");
        expect(text).not.toContain(MARKER);
        expect(text).not.toContain("::");
    },
    () => {
        const found = diagnostics(FAILED_LOG.split("\n"));
        // A summary that holds a private value is not printed, and its place is said.
        const text = render(
            found,
            [["x/inputs.enc.yaml: k", "403"]],
            findings,
            [],
        ).join("\n");
        expect(text).not.toContain("403 Resource");
        expect(text).toContain("x/inputs.enc.yaml: k");
        // A failure with no diagnostic at all is said, not hidden.
        expect(render([], [], () => [], ["dns"]).join("\n")).toContain(
            "no error diagnostic",
        );
    },
);
