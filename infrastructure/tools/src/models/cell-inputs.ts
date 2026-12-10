// The structure of the encrypted inputs of a cell (`cells/<codename>/inputs.enc.yaml`) and of
// `tenants.enc.yaml`. sops keeps the keys in clear and encrypts every value, so the structure is read
// without a key and a value is never decrypted: what is typed is which sections a cell may have,
// which fields each has, and that every value is encrypted (a value in clear is a fault).
import { readFileSync } from "node:fs";

import { FileError, parseYamlText } from "../../../../shared/core/src/index.ts";

export const SECTIONS = {
    catch_all: ["enabled", "forward_to"],
    company_sending: ["mail_from_label", "zone"],
    project: ["billing_account", "labels", "project_id", "project_name"],
    server_side_tagging: ["container_config", "hostname", "startup_cpu_boost"],
    budget_channel: ["display_name", "email", "id"],
    interfaces_off: ["reason"],
    records: [
        "comment",
        "content",
        "flatten_cname",
        "id",
        "name",
        "priority",
        "proxied",
        "ttl",
        "type",
        "zone",
    ],
    redirects: ["id", "name", "rules"],
    sending: ["domain", "id"],
    sites: [
        "bucket",
        "custom_domain_id",
        "deployment_policy_id",
        "environment",
        "hostname",
        "repository",
        "status",
        "status_domain_id",
    ],
    watched_sites: ["hostname", "repository"],
    zones: ["dnssec", "hsts", "id", "name"],
} as const satisfies Record<string, readonly string[]>;

export type Section = keyof typeof SECTIONS;

/** A value sops has encrypted, or a list or a mapping of them (an empty mapping holds nothing to encrypt). */
export function isEncrypted(value: unknown): boolean {
    if (typeof value === "string") return value.startsWith("ENC[");
    if (Array.isArray(value)) return value.every(isEncrypted);
    if (value !== null && typeof value === "object")
        return Object.values(value).every(isEncrypted);
    return false;
}

const isMapping = (value: unknown): value is Record<string, unknown> =>
    value !== null && typeof value === "object" && !Array.isArray(value);

/** What is wrong with the structure of the parsed inputs of a cell, one line each; never a value. */
export function cellFaults(data: unknown): string[] {
    if (!isMapping(data)) return ["is not a mapping"];
    const faults: string[] = [];
    for (const [section, body] of Object.entries(data)) {
        if (section === "sops") continue;
        const fields = (
            SECTIONS as Record<string, readonly string[] | undefined>
        )[section];
        if (fields === undefined) {
            faults.push(`${section}: is not a section of a cell`);
            continue;
        }
        if (!isMapping(body)) {
            faults.push(`${section}: is not a mapping`);
            continue;
        }
        // company_sending and project hold their fields directly; the others hold one entry per key.
        const direct =
            section === "company_sending" ||
            section === "project" ||
            section === "server_side_tagging" ||
            section === "budget_channel";
        const entries: [string, unknown][] = direct
            ? [[section, body]]
            : Object.entries(body);
        for (const [key, entry] of entries) {
            if (!isMapping(entry)) {
                faults.push(`${section}.${key}: is not a mapping`);
                continue;
            }
            for (const [field, value] of Object.entries(entry)) {
                const at = direct
                    ? `${section}.${field}`
                    : `${section}.${key}.${field}`;
                if (!fields.includes(field))
                    faults.push(`${at}: is not a field of ${section}`);
                else if (!isEncrypted(value))
                    faults.push(`${at}: is not encrypted`);
            }
        }
    }
    return faults;
}

/** `tenants.enc.yaml`: one entry per codename, with a name and the domains, all encrypted. */
export function tenantsFaults(data: unknown): string[] {
    if (!isMapping(data)) return ["is not a mapping"];
    const faults: string[] = [];
    for (const [codename, entry] of Object.entries(data)) {
        if (codename === "sops") continue;
        if (!/^[a-z]+-[a-z]+$/.test(codename))
            faults.push(`${codename}: is not a codename`);
        if (!isMapping(entry)) {
            faults.push(`${codename}: is not a mapping`);
            continue;
        }
        for (const field of ["name", "domains"])
            if (!(field in entry))
                faults.push(`${codename}.${field}: is missing`);
        for (const [field, value] of Object.entries(entry)) {
            if (!["name", "domains"].includes(field))
                faults.push(`${codename}.${field}: is not a field of a tenant`);
            else if (!isEncrypted(value))
                faults.push(`${codename}.${field}: is not encrypted`);
        }
    }
    return faults;
}

/** Reads the structure of an encrypted file as data, failing with the file; the values stay encrypted. */
export function loadEncrypted(file: string): unknown {
    return parseYamlText(file, readFileSync(file, "utf8"));
}

export function checkCell(file: string): void {
    const faults = cellFaults(loadEncrypted(file));
    if (faults.length > 0) throw new FileError(file, "", faults.join("; "));
}
