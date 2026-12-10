// The metering ledger (decision 2026-12-10-the-metering-ledger-starts-now): the schema of a record,
// derived from shared/facts/ledger.cue; where a producer's records are written, and how they are
// read back; the monthly report, computed from the records alone.
import { createHash } from "node:crypto";

import { Ajv } from "ajv";

import { facts, FileError } from "../../../core/src/index.ts";

type Ledger = typeof facts.ledger;
type Fields = Ledger["fields"];
export type LedgerKind = Fields[keyof Fields]["kind"];
export type Unit = Ledger["units"][number];
export type Currency = Ledger["currencies"][number];
export type Outcome = Ledger["outcomes"][number];

interface KindValue {
    timestamp: string;
    trace: string;
    identifier: string;
    codename: string;
    count: number;
    decimal: string;
    currency: Currency;
    unit: Unit;
    outcome: Outcome;
}

/** A record, typed from the fields of the schema: a field the schema does not have does not compile. */
export type LedgerRecord = {
    readonly [F in keyof Fields]: Fields[F]["nullable"] extends true
        ? KindValue[Fields[F]["kind"]] | null
        : KindValue[Fields[F]["kind"]];
};

/** A record before its version and trace are stamped: what a producer states. */
export type Usage = Omit<LedgerRecord, "schema_version" | "trace_id">;

/** The JSON Schema of each kind. None is free text: a string kind has a pattern without spaces or a closed list. */
const KIND_SCHEMAS: { readonly [K in LedgerKind]: object } = {
    timestamp: {
        type: "string",
        pattern: "^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$",
    },
    trace: { type: "string", pattern: "^[0-9a-f]{32}$" },
    identifier: {
        type: "string",
        pattern: "^[a-z0-9][a-z0-9._:@/-]*$",
        maxLength: 128,
    },
    codename: { type: "string", pattern: "^[a-z]+(-[a-z]+)*$", maxLength: 40 },
    count: { type: "integer", minimum: 0 },
    decimal: {
        type: "string",
        pattern: "^[0-9]+(\\.[0-9]+)?$",
        maxLength: 32,
    },
    currency: { enum: facts.ledger.currencies },
    unit: { enum: facts.ledger.units },
    outcome: { enum: facts.ledger.outcomes },
};

const STRUCTURED: ReadonlySet<string> = new Set(Object.keys(KIND_SCHEMAS));

/** Words that name content, never metadata: a field so named is refused whatever its kind. */
const CONTENT_WORDS = [
    "prompt",
    "response",
    "message",
    "text",
    "body",
    "content",
    "document",
    "input",
    "output",
    "description",
    "comment",
    "note",
    "query",
    "answer",
];

/**
 * The fields of a schema that could hold text a user wrote: a kind outside the structured ones, or a
 * name that says content. Empty for the schema of the facts.
 */
export function contentFaults(
    fields: Readonly<Record<string, { readonly kind: string }>>,
): string[] {
    const faults: string[] = [];
    for (const [name, field] of Object.entries(fields)) {
        if (!STRUCTURED.has(field.kind))
            faults.push(`${name}: kind ${field.kind} is not structured`);
        const word = CONTENT_WORDS.find((w) => name.split("_").includes(w));
        if (word !== undefined)
            faults.push(`${name}: the name says content (${word})`);
    }
    return faults;
}

/** The JSON Schema (draft-07) of a record of the version in the facts: closed, every field required. */
export function recordSchema(): object {
    const properties: Record<string, object> = {};
    for (const [name, field] of Object.entries(facts.ledger.fields)) {
        const base =
            name === "schema_version"
                ? { const: facts.ledger.version }
                : KIND_SCHEMAS[field.kind];
        properties[name] = field.nullable
            ? { anyOf: [base, { type: "null" }] }
            : base;
    }
    return {
        $schema: "http://json-schema.org/draft-07/schema#",
        type: "object",
        additionalProperties: false,
        required: Object.keys(facts.ledger.fields),
        properties,
    };
}

const validator = new Ajv({ allErrors: true, strict: true }).compile(
    recordSchema(),
);

/** Parses one line of the ledger; fails with the place and the field of the first fault. */
export function parseRecord(line: string, where: string): LedgerRecord {
    let value: unknown;
    try {
        value = JSON.parse(line);
    } catch {
        throw new FileError(where, "", "is not JSON");
    }
    if (validator(value)) return value as LedgerRecord;
    const [first] = validator.errors ?? [];
    throw new FileError(
        where,
        first?.instancePath ?? "",
        `${first?.message ?? "does not match"} (ledger schema version ${String(facts.ledger.version)})`,
    );
}

/** The trace of a record a batch producer writes: the same usage always gets the same trace. */
export function traceOf(...parts: readonly string[]): string {
    return createHash("sha256")
        .update(parts.join("\u0000"))
        .digest("hex")
        .slice(0, 32);
}

/** Stamps the version and the trace on what a producer states, and checks it against the schema. */
export function recordOf(usage: Usage, producer: string): LedgerRecord {
    const record = {
        schema_version: facts.ledger.version,
        trace_id: traceOf(
            producer,
            usage.timestamp,
            usage.node,
            usage.model ?? "",
            usage.unit ?? "",
            usage.outcome,
        ),
        ...usage,
    };
    return parseRecord(JSON.stringify(record), `producer ${producer}`);
}

/** The lines of an object of the ledger, each record with its fields in the order of the schema. */
export function linesOf(records: readonly LedgerRecord[]): string {
    const order = Object.keys(facts.ledger.fields) as (keyof LedgerRecord)[];
    return records
        .map(
            (r) =>
                `${JSON.stringify(Object.fromEntries(order.map((k) => [k, r[k]])))}\n`,
        )
        .join("");
}

const DAY = /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/;
const MONTH = /^[0-9]{4}-[0-9]{2}$/;

/** Where the records of a producer for a day live: one object, written once. */
export function recordKey(day: string, producer: string): string {
    if (!DAY.test(day))
        throw new FileError("arguments", "day", "is not YYYY-MM-DD");
    const [y, m, d] = day.split("-");
    return `records/v${String(facts.ledger.version)}/${y}/${m}/${d}/${producer}.jsonl`;
}

/** Where the report of a month lives. */
export function reportKey(month: string): string {
    if (!MONTH.test(month))
        throw new FileError("arguments", "month", "is not YYYY-MM");
    return `reports/v${String(facts.ledger.version)}/${month}.md`;
}

/** The arguments of the one write the ledger makes: a new object, refused by the storage when one exists. */
export function putOnceArgs(
    bucket: string,
    key: string,
    file: string,
): string[] {
    return [
        "s3api",
        "put-object",
        "--bucket",
        bucket,
        "--key",
        key,
        "--body",
        file,
        "--if-none-match",
        "*",
    ];
}

/** The faults of a write to the ledger: anything but a put that the storage refuses over an existing object. */
export function writeOnceFaults(args: readonly string[]): string[] {
    const faults: string[] = [];
    if (args[0] !== "s3api" || args[1] !== "put-object")
        faults.push(
            `the write is ${args.slice(0, 2).join(" ")}, not s3api put-object`,
        );
    const at = args.indexOf("--if-none-match");
    if (at < 0 || args[at + 1] !== "*")
        faults.push("the write does not carry --if-none-match *");
    const keyAt = args.indexOf("--key");
    const key = keyAt < 0 ? "" : (args[keyAt + 1] ?? "");
    if (
        !/^(records\/v[0-9]+\/[0-9]{4}\/[0-9]{2}\/[0-9]{2}\/[a-z-]+\.jsonl|reports\/v[0-9]+\/[0-9]{4}-[0-9]{2}\.md)$/.test(
            key,
        )
    )
        faults.push(
            `the key ${key} is not a record of a producer for a day or a report of a month`,
        );
    return faults;
}

/** Whether a failed write failed because the object exists: the day was already written. */
export function alreadyWritten(message: string): boolean {
    return /PreconditionFailed|\(412\)|status code: 412/.test(message);
}

/** The days of a month from the start of the ledger on, each as YYYY-MM-DD. */
export function daysOf(
    month: string,
    start: string = facts.ledger.start,
): string[] {
    reportKey(month);
    const [y, m] = month.split("-").map(Number) as [number, number];
    const last = new Date(Date.UTC(y, m, 0)).getUTCDate();
    const days: string[] = [];
    for (let d = 1; d <= last; d++) {
        const day = `${month}-${String(d).padStart(2, "0")}`;
        if (day >= start) days.push(day);
    }
    return days;
}

/** The producers that are on, by name. */
export function enabledProducers(): string[] {
    return Object.entries(facts.ledger.producers)
        .filter(([, p]) => p.enabled)
        .map(([name]) => name);
}

/** The objects a month's report needs and that the ledger does not hold. */
export function missingObjects(
    month: string,
    held: ReadonlySet<string>,
    producers: readonly string[] = enabledProducers(),
): string[] {
    return daysOf(month).flatMap((day) =>
        producers.map((p) => recordKey(day, p)).filter((key) => !held.has(key)),
    );
}

/** The service of a record: the first segment of its node. */
export function serviceOf(record: LedgerRecord): string {
    return record.node.split("/")[0] ?? record.node;
}

function rows(m: ReadonlyMap<string, string>): string[] {
    return [...m.entries()]
        .toSorted(([a], [b]) => a.localeCompare(b))
        .map(([k, v]) => `| ${k} | ${v} |`);
}

function add(a: string, b: string): string {
    return (Number(a) + Number(b)).toFixed(6);
}

/**
 * The report of a month, from the records alone: the cost per tenant that pays and per service, by
 * currency, and the quantities that carry no cost. Each record is counted once.
 */
export function reportOf(
    month: string,
    records: readonly LedgerRecord[],
): string {
    const costs = new Map<string, string>();
    const quantities = new Map<string, string>();
    for (const r of records) {
        if (!r.timestamp.startsWith(`${month}-`)) continue;
        if (r.cost !== null && r.currency !== null) {
            const key = `${r.billing_tenant} | ${serviceOf(r)} | ${r.currency}`;
            costs.set(key, add(costs.get(key) ?? "0", r.cost));
        } else if (r.quantity !== null && r.unit !== null) {
            const key = `${r.billing_tenant} | ${serviceOf(r)} | ${r.unit}`;
            quantities.set(key, add(quantities.get(key) ?? "0", r.quantity));
        }
    }
    return [
        `# The cost of ${month}, from the metering ledger`,
        "",
        `Computed from ${String(records.length)} records of schema version ${String(facts.ledger.version)}; no other source.`,
        "",
        "## Cost per tenant and service",
        "",
        "| Tenant that pays | Service | Currency | Cost |",
        "| --- | --- | --- | --- |",
        ...rows(costs),
        "",
        "## Usage without a cost",
        "",
        "| Tenant that pays | Service | Unit | Quantity |",
        "| --- | --- | --- | --- |",
        ...rows(quantities),
        "",
    ].join("\n");
}
