// The test of the bindings of a Worker, in the Workers runtime: each binding
// that wrangler.jsonc declares is present in `env` and works as its kind does,
// and every name the code reads from `env` is declared there, so a binding
// renamed in the configuration or in the code breaks the test. The platform
// creates what is bound (infrastructure/); this is the Worker's side
// of that boundary. A bucket is bound by name for each site, so the code does
// not read it as env.NAME and is not checked for being read.
import { env } from "cloudflare:test";
import { expect } from "vitest";

/** What wrangler.jsonc declares of the bindings, as far as the test reads it. */
interface Declared {
    kv_namespaces?: { binding: string }[];
    r2_buckets?: { binding: string }[];
    d1_databases?: { binding: string }[];
    queues?: { producers?: { binding: string }[] };
    secrets?: { required?: string[] };
    vars?: Record<string, unknown>;
}

const names = (list: { binding: string }[] | undefined): string[] => (list ?? []).map((b) => b.binding);

/** A binding as the test uses it: of whatever kind, probed by its methods. */
// oxlint-disable-next-line typescript/no-explicit-any
type Binding = any;

/**
 * The declaration and the names the code reads come from the configuration of
 * vitest (bindings-config.ts). The test itself is written in the file of each
 * Worker, with its name, because the list of tests reads the files as text.
 * `tests` are names that only the tests provide and the code may read.
 */
export async function exerciseBindings({ tests = [] }: { tests?: string[] } = {}): Promise<void> {
    const bound = env as unknown as Record<string, Binding>;
    const declared = bound["DECLARED_BINDINGS"] as Declared;
    const used = bound["USED_ENVIRONMENT"] as string[];
    const kv = names(declared.kv_namespaces);
    const buckets = names(declared.r2_buckets);
    const databases = names(declared.d1_databases);
    const producers = names(declared.queues?.producers);
    const secrets = declared.secrets?.required ?? [];
    const vars = Object.entries(declared.vars ?? {});
    const all = [...kv, ...buckets, ...databases, ...producers, ...secrets, ...vars.map(([name]) => name)];
    expect(all.length).toBeGreaterThan(0);

    for (const name of kv) {
        await bound[name].put("bindings-probe", "x");
        expect(await bound[name].get("bindings-probe"), `the list ${name}`).toBe("x");
        await bound[name].delete("bindings-probe");
    }
    for (const name of buckets) {
        await bound[name].put("bindings-probe", "x");
        expect(await bound[name].head("bindings-probe"), `the bucket ${name}`).not.toBeNull();
        await bound[name].delete("bindings-probe");
    }
    for (const name of databases) {
        expect(await bound[name].prepare("SELECT 1 AS one").first("one"), `the database ${name}`).toBe(1);
    }
    for (const name of producers) {
        expect(typeof bound[name].send, `the queue ${name}`).toBe("function");
        expect(typeof bound[name].sendBatch, `the queue ${name}`).toBe("function");
    }
    for (const [name, value] of vars) expect(bound[name], `the variable ${name}`).toBe(value);
    for (const name of secrets) expect(bound[name], `the secret ${name}`).toBeTruthy();

    const undeclared = used.filter((name) => !all.includes(name) && !tests.includes(name));
    expect(undeclared, `read by the code, declared nowhere in wrangler.jsonc: ${undeclared.join(", ")}`).toEqual([]);
    const unused = [...kv, ...databases, ...producers, ...secrets].filter((name) => !used.includes(name));
    expect(unused, `declared, read by no code: ${unused.join(", ")}`).toEqual([]);
}
