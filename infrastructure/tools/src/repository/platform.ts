// What the code of the platform must declare: the state store and the keys cannot be removed, the
// procedures are written, merge settings, no issues, the licence, and the repositories the code creates.
export const PROTECTED = [
    "google_storage_bucket",
    "google_kms_crypto_key",
    "google_project",
] as const;
const BLOCK = /^resource "(\w+)" "(\w+)" \{\n(.*?)^\}/gms;

/**
 * `files` is {name: text} of the OpenTofu files. OpenTofu refuses a plan that destroys a resource
 * marked `prevent_destroy`, and the mark cannot be read from a plan: it is read from the code. The
 * project also carries a lien, which the platform itself enforces.
 */
export function removableFaults(
    files: Readonly<Record<string, string>>,
): string[] {
    const faults: string[] = [];
    const found = new Set<string>();
    const liens: string[] = [];
    for (const [name, text] of Object.entries(files)) {
        for (const m of text.matchAll(BLOCK)) {
            const [, kind = "", resource = "", body = ""] = m;
            if (kind === "google_resource_manager_lien") liens.push(body);
            if (!(PROTECTED as readonly string[]).includes(kind)) continue;
            found.add(kind);
            if (!/^\s*prevent_destroy\s*=\s*true$/m.test(body))
                faults.push(`${name}: ${kind}.${resource} can be destroyed`);
        }
    }
    for (const kind of PROTECTED)
        if (!found.has(kind)) faults.push(`${kind}: described by no unit`);
    if (!liens.some((body) => body.includes("resourcemanager.projects.delete")))
        faults.push("no lien forbids deleting the project");
    return faults;
}

/** The procedure of each case the requirement names, and what it must tell to do. */
export const PROCEDURES: Readonly<Record<string, string>> = {
    "bootstrap.md": "mise run bootstrap",
    "secrets.md": "mise run secrets:set",
    "state.md": "mise run pipeline:plan",
    "leaked-credential.md": "secrets.md",
};

/** `runbooks` is {file name: text}; `tasks` the names of the tasks that exist. */
export function procedureFaults(
    runbooks: Readonly<Record<string, string>>,
    tasks: ReadonlySet<string>,
): string[] {
    const faults: string[] = [];
    for (const [name, mention] of Object.entries(PROCEDURES))
        if (!(runbooks[name] ?? "").includes(mention))
            faults.push(`${name} does not mention ${mention}`);
    for (const [name, text] of Object.entries(runbooks))
        for (const m of text.matchAll(/mise run ([a-z:-]+)/g))
            if (!tasks.has(m[1] ?? ""))
                faults.push(`${name}: no task ${m[1] ?? ""}`);
    return faults;
}

/** `settings` is {repository: {name: value}}: every repository declares `setting` and sets it on. */
export function mergeSettingFaults(
    settings: Readonly<Record<string, Readonly<Record<string, unknown>>>>,
    setting: string,
): string[] {
    return Object.entries(settings)
        .toSorted(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0))
        .filter(([, declared]) => declared[setting] !== true)
        .map(([repository]) => `${repository}: ${setting} is not true`);
}

export const ISSUE_USE =
    /(^|[\s:])issues:\s*(?!read\s*$)\S|permission-issues:\s*(?!read\s*$)\S|gh\s+issue|gh\s+api\s+\S*\/issues/m;

export interface RenovateGlobal {
    readonly dependencyDashboard?: unknown;
    readonly force?: { readonly dependencyDashboard?: unknown };
}

/** Issues are off, nothing uses one, and the dependency tool keeps no dashboard. */
export function issueFaults(
    settings: Readonly<Record<string, unknown>>,
    texts: Readonly<Record<string, string>>,
    renovate: RenovateGlobal,
): string[] {
    const faults: string[] = [];
    if (settings["has_issues"] !== false)
        faults.push("the declared settings do not turn issues off");
    for (const [name, text] of Object.entries(texts).toSorted(([a], [b]) =>
        a < b ? -1 : a > b ? 1 : 0,
    ))
        if (ISSUE_USE.test(text)) faults.push(`${name}: uses issues`);
    if (renovate.dependencyDashboard !== false)
        faults.push("the dependency dashboard is not off");
    if (renovate.force?.dependencyDashboard !== false)
        faults.push(
            "the dependency dashboard is not forced off for every repository",
        );
    return faults;
}

export interface Annotation {
    readonly path?: string | readonly string[];
    readonly "SPDX-License-Identifier"?: string;
}

/** The annotation of the root REUSE.toml that covers this folder, whole. */
export function coversFolder(annotation: Annotation): boolean {
    const paths =
        typeof annotation.path === "string"
            ? [annotation.path]
            : (annotation.path ?? []);
    return paths.includes("**") || paths.includes("infrastructure/**");
}

/** The annotation that covers every file gives the one licence, and its text is kept with the repository. */
export function licenceFaults(
    annotations: readonly Annotation[],
    licenceFiles: ReadonlySet<string>,
): string[] {
    const faults: string[] = [];
    const covering = annotations.filter(coversFolder);
    if (covering.length !== 1)
        faults.push("no single annotation covers every file");
    else if (covering[0]?.["SPDX-License-Identifier"] !== "AGPL-3.0-or-later")
        faults.push("the default licence is not AGPL-3.0-or-later");
    if (!licenceFiles.has("AGPL-3.0-or-later.txt"))
        faults.push("LICENSES/AGPL-3.0-or-later.txt is missing");
    return faults;
}

/** Where a repository the code creates must be named: merge settings, the map, the updates, and its creation. */
export function createdRepositoryFaults(
    name: string,
    settings: Readonly<Record<string, unknown>>,
    nodes: Readonly<Record<string, unknown>>,
    updates: string,
    creation: string,
): string[] {
    const faults: string[] = [];
    if (!(name in settings)) faults.push("no merge settings");
    if (!(`repo:${name}` in nodes)) faults.push("not in architecture.toml");
    const covered =
        (updates.split("repositories:")[1] ?? "")
            .trim()
            .split(/\s+/)[0]
            ?.split(",") ?? [];
    if (!covered.includes(name)) faults.push("not in the updates repositories");
    if (
        !creation.includes(`${name} = {`) ||
        !/auto_init\s+= false/.test(creation)
    )
        faults.push("not created empty by source-control/repositories.tf");
    if (!creation.includes("prevent_destroy = true"))
        faults.push("its creation may be destroyed by a plan");
    return faults;
}
