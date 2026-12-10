// What a run prints and keeps: the result of each unit, the sealing of a log, the credentials.
import { existsSync } from "node:fs";
import { join } from "node:path";

import { expect } from "vitest";

import { credentials, results, seal } from "../../src/pipeline/lib.ts";
import { fake, MARKER, OPAQUE, variant } from "./support.ts";

variant(
    "test_the_result_of_a_run_is_the_name_and_outcome_of_each_unit",
    () => {
        const f = fake();
        const report = [
            { Name: "dns", Result: "succeeded", Detail: MARKER },
            {
                Name: "edge",
                Result: "failed",
                Reason: "run failed",
                Output: MARKER,
            },
        ];
        f.write(".cache/pipeline/report.json", JSON.stringify(report));
        const lines = results(f.context);
        expect(lines).toEqual(["dns: succeeded", "edge: failed (run failed)"]);
        expect(lines.join()).not.toContain(MARKER);
    },
    () => {
        const f = fake();
        f.write(
            ".cache/pipeline/report.json",
            JSON.stringify([{ Name: "x", Result: "failed", Reason: MARKER }]),
        );
        expect(results(f.context)).toEqual([`x: failed (${MARKER})`]);
    },
);

variant(
    "test_the_result_of_a_run_is_the_name_and_outcome_of_each_unit_no_report",
    () => {
        expect(results(fake().context)).toEqual(["no unit was run"]);
    },
    () => {
        const f = fake();
        f.write(".cache/pipeline/report.json", "[]");
        expect(results(f.context)).toEqual([]);
    },
);

variant(
    "test_a_run_log_is_encrypted_and_never_printed",
    () => {
        const f = fake({
            respond: (call) =>
                call.program === "sops"
                    ? { stdout: '{"sealed":true}\n' }
                    : undefined,
        });
        f.write(".cache/pipeline/log/plan.log", MARKER);
        seal(f.context, "plan");
        expect(
            f.read(".cache/pipeline/artifact/plan.log.enc.json").trim(),
        ).toBe('{"sealed":true}');
        expect(existsSync(join(f.root, ".cache/pipeline/log/plan.log"))).toBe(
            false,
        );
        expect([...f.printed, ...f.errors].join()).not.toContain(MARKER);
    },
    () => {
        const f = fake();
        f.write(".cache/pipeline/log/plan.log", MARKER);
        seal(f.context, "plan");
        const [call] = f.calls;
        expect(call?.args).toContain("--filename-override");
        expect(call?.args).toContain(".cache/pipeline/log/plan.log");
    },
);

variant(
    "test_a_run_log_is_encrypted_and_never_printed_unencryptable",
    () => {
        const f = fake({
            respond: (call) =>
                call.program === "sops" ? { status: 1 } : undefined,
        });
        f.write(".cache/pipeline/log/plan.log", MARKER);
        seal(f.context, "plan");
        expect(f.errors.join()).toContain("not kept");
        expect(existsSync(join(f.root, ".cache/pipeline/log/plan.log"))).toBe(
            false,
        );
        expect(
            existsSync(
                join(f.root, ".cache/pipeline/artifact/plan.log.enc.json"),
            ),
        ).toBe(false);
        expect([...f.printed, ...f.errors].join()).not.toContain(MARKER);
    },
    () => {
        const f = fake({
            respond: (call) =>
                call.program === "sops" ? { stdout: "{}" } : undefined,
        });
        f.write(".cache/pipeline/log/plan.log", MARKER);
        seal(f.context, "plan");
        expect(f.errors).toEqual([]);
        expect(
            existsSync(
                join(f.root, ".cache/pipeline/artifact/plan.log.enc.json"),
            ),
        ).toBe(true);
    },
);

variant(
    "test_a_run_log_is_encrypted_and_never_printed_credentials",
    () => {
        const f = fake({
            respond: (call) =>
                call.program === "sops"
                    ? { stdout: JSON.stringify({ PLAIN_TOKEN: OPAQUE }) }
                    : undefined,
        });
        credentials(f.context, "plan");
        expect(f.context.env["PLAIN_TOKEN"]).toBe(OPAQUE);
        expect([...f.printed, ...f.errors].join()).not.toContain(OPAQUE);
    },
    () => {
        const f = fake();
        credentials(f.context, "plan");
        expect(f.context.env["PLAIN_TOKEN"]).toBeUndefined();
    },
);
