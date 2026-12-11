// What the configuration of a Worker must say of its logs (requirement
// everyWorkerDeclaresItsLogsAndRecordsNoInvocation): the invocation log, which records the URL with its query
// and the request headers, is off, and the head sampling rate is declared.
export interface WorkerConfig {
    /** The path of the configuration, named in a fault. */
    readonly name: string;
    /** The configuration as wrangler reads it, already parsed. */
    readonly config: unknown;
}

const field = (value: unknown, name: string): unknown =>
    value !== null && typeof value === "object"
        ? (value as Record<string, unknown>)[name]
        : undefined;

export function workerLogFaults({ name, config }: WorkerConfig): string[] {
    const observability = field(config, "observability");
    const faults: string[] = [];
    if (field(field(observability, "logs"), "invocation_logs") !== false)
        faults.push(
            `${name}: the invocation log is on; set observability.logs.invocation_logs to false in services/workers.cue`,
        );
    const rate = field(observability, "head_sampling_rate");
    if (typeof rate !== "number" || !(rate > 0 && rate <= 1))
        faults.push(
            `${name}: no head sampling rate of logs between 0 and 1 is declared`,
        );
    return faults;
}
