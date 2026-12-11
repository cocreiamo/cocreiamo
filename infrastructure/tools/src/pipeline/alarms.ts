// Reads the alarms that otherwise only send an e-mail and writes them as the evidence of a work
// record (requirement aCostOrStatusAlarmBecomesAWorkRecord): the heartbeats that are down, from
// the service of the heartbeats, and the thresholds of the budget that were crossed, from the topic
// the budget speaks to (bootstrap/spending.tf). The messages of the topic are pulled and never
// acknowledged, so the next day reads them again; the record is written once by its day.
//
// Usage: pipeline-alarms <evidence file>
//
// Writes the evidence only when an alarm is raised, and says `found=true|false` in GITHUB_OUTPUT.
// No amount of money is written: a threshold is a share of the budget, which the code already states.
import { mkdirSync, rmSync, writeFileSync } from "node:fs";
import { dirname } from "node:path";

import { type Context, finish, refuse, writeOutput } from "./context.ts";
import { credentials, signIn } from "./lib.ts";

export const CHECKS = "https://healthchecks.io/api/v3/checks/";
export const SUBSCRIPTION = "budget-alerts-drift-check";

function recordOf(value: unknown): Record<string, unknown> {
    return value !== null && typeof value === "object" && !Array.isArray(value)
        ? (value as Record<string, unknown>)
        : {};
}

function listOf(value: unknown): unknown[] {
    return Array.isArray(value) ? value : [];
}

function text(value: unknown): string {
    return typeof value === "string" ? value : "";
}

/** The heartbeats that are down, from the list of checks the service gives. */
export function downChecks(answer: unknown): string[] {
    return listOf(recordOf(answer)["checks"])
        .map(recordOf)
        .filter((check) => check["status"] === "down")
        .map(
            (check) =>
                `The heartbeat "${text(check["name"])}" is down: what pings it has stopped.`,
        );
}

/** The thresholds crossed, from the messages of a pull of the budget's subscription (schema 1.0). */
export function crossedThresholds(answer: unknown): string[] {
    const found: string[] = [];
    for (const received of listOf(recordOf(answer)["receivedMessages"])) {
        const data = text(recordOf(recordOf(received)["message"])["data"]);
        let body: Record<string, unknown>;
        try {
            body = recordOf(
                JSON.parse(Buffer.from(data, "base64").toString("utf8")),
            );
        } catch {
            continue;
        }
        const name = text(body["budgetDisplayName"]);
        const month = text(body["costIntervalStart"]).slice(0, 7);
        for (const [field, basis] of [
            ["alertThresholdExceeded", "spent"],
            ["forecastThresholdExceeded", "forecast"],
        ] as const) {
            const share = body[field];
            if (typeof share === "number" && share > 0)
                found.push(
                    `The budget "${name}" crossed ${String(Math.round(share * 100))}% of its amount (${basis}) in ${month}.`,
                );
        }
    }
    return found;
}

/** The evidence of the record: one line per alarm, each once, in order; empty when none is raised. */
export function evidence(raised: readonly string[]): string {
    const lines = [...new Set(raised)].toSorted();
    return lines.length === 0
        ? ""
        : `${lines.map((line) => `- ${line}`).join("\n")}\n`;
}

export function alarms(
    context: Context,
    argv: readonly string[],
): Promise<number> {
    return finish(context, async () => {
        const [file] = argv;
        if (file === undefined || file === "") refuse(1, "the evidence file");
        signIn(context);
        credentials(context, "plan");
        const key = context.env["HEALTHCHECKSIO_API_KEY"] ?? "";
        if (key === "") refuse(1, "HEALTHCHECKSIO_API_KEY is not set");
        const project = context.env["GOOGLE_CLOUD_PROJECT"] ?? "";
        if (project === "") refuse(1, "GOOGLE_CLOUD_PROJECT is not set");

        const checks = await context.fetch(CHECKS, {
            headers: { "X-Api-Key": key },
        });
        if (!checks.ok) refuse(1, "the heartbeats could not be read");

        const token =
            context.env["GOOGLE_OAUTH_ACCESS_TOKEN"] ??
            context
                .exec("gcloud", ["auth", "print-access-token"])
                .stdout.trim();
        if (token === "") refuse(1, "no access token for the budget's topic");
        const pulled = await context.fetch(
            `https://pubsub.googleapis.com/v1/projects/${project}/subscriptions/${SUBSCRIPTION}:pull`,
            {
                method: "POST",
                headers: {
                    Authorization: `Bearer ${token}`,
                    "Content-Type": "application/json",
                },
                body: JSON.stringify({ maxMessages: 100 }),
            },
        );
        if (!pulled.ok) refuse(1, "the budget's topic could not be read");

        const written = evidence([
            ...downChecks(await checks.json()),
            ...crossedThresholds(await pulled.json()),
        ]);
        rmSync(file, { force: true });
        if (written !== "") {
            mkdirSync(dirname(file), { recursive: true });
            writeFileSync(file, written);
        }
        writeOutput(context, `found=${String(written !== "")}`);
        context.out(
            written === "" ? "no alarm is raised" : "an alarm is raised",
        );
        return 0;
    });
}
