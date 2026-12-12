import { parse } from "yaml";

/** The plugins a backend adds, in the order of its index. */
export function pluginsOf(index: string): string[] {
    return [...index.matchAll(/backend\.add\(\s*import\('([^']+)'\)/g)].map((match) => match[1] ?? "");
}

/** The actions the steps of a template run. */
export function actionsOf(template: string): string[] {
    const steps = (parse(template) as { spec: { steps: { action: string }[] } }).spec.steps;
    return steps.map((step) => step.action);
}

/** The actions a template may run: it writes its files, then opens a pull request. */
export const ALLOWED_ACTIONS = ["fetch:template", "publish:github:pull-request"];

/** What is wrong with the sign-in of a backend: it must add the Access provider and no other one. */
export function signInFaults(plugins: string[]): string[] {
    const faults: string[] = [];
    if (!plugins.includes("@backstage/plugin-auth-backend-module-cloudflare-access-provider")) faults.push("no Access provider");
    for (const plugin of plugins)
        if (/plugin-auth-backend-module-(?!cloudflare-access)/.test(plugin)) faults.push(`another provider: ${plugin}`);
    return faults;
}

/** The names of the keys that hold a credential. */
const CREDENTIAL_KEYS = new Set(["token", "privateKey", "clientSecret", "webhookSecret", "password", "secret"]);

/** Every credential of a configuration that is not a reference to an environment name. */
export function credentialFaults(config: string): string[] {
    const faults: string[] = [];
    const walk = (node: unknown, path: string): void => {
        if (Array.isArray(node)) node.forEach((item, i) => walk(item, `${path}[${i}]`));
        else if (node !== null && typeof node === "object")
            for (const [key, value] of Object.entries(node)) walk(value, `${path}.${key}`);
        else if (CREDENTIAL_KEYS.has(path.split(".").at(-1) ?? "") && !/^\$\{[A-Z][A-Z0-9_]*\}$/.test(String(node))) faults.push(path);
    };
    walk(parse(config), "");
    return faults;
}

/** What is wrong with the database of a configuration: it must be SQLite in memory. */
export function databaseFaults(config: string): string[] {
    const database = (parse(config) as { backend?: { database?: { client?: string; connection?: unknown } } }).backend?.database;
    const faults: string[] = [];
    if (database?.client !== "better-sqlite3") faults.push("not SQLite");
    if (database?.connection !== ":memory:") faults.push("not in memory");
    return faults;
}
