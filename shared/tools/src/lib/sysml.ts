// Reading a requirements model through the JSON export of the SysML v2 Pilot Implementation, never
// by parsing the text ourselves. The one reader of the organization: the tests of this repository and
// the task `requirements:trace` use it, and a product reaches it through its `shared/` pointer.
import { spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import {
    closeSync,
    copyFileSync,
    existsSync,
    mkdirSync,
    openSync,
    readFileSync,
    readdirSync,
    renameSync,
    statSync,
    unlinkSync,
} from "node:fs";
import { basename, dirname, join, relative, resolve } from "node:path";

import { capture } from "../../../core/src/index.ts";

/** A reference to another element of the export. */
export interface Ref {
    readonly "@id": string;
}

/** An element of the export: the fields the readers use, all optional but the identity and the type. */
export interface Element {
    readonly "@id": string;
    readonly "@type": string;
    readonly declaredName?: string;
    readonly declaredShortName?: string;
    readonly body?: string;
    readonly value?: string | number;
    readonly operator?: string;
    readonly kind?: string;
    readonly memberName?: string;
    readonly ownedRelationship?: readonly Ref[];
    readonly ownedRelatedElement?: readonly Ref[];
    readonly owner?: Ref;
    readonly referencedFeature?: Ref;
    readonly redefinedFeature?: Ref;
    readonly memberElement?: Ref;
    readonly type?: Ref;
}

/** The elements of a model, by id. */
export type Model = ReadonlyMap<string, Element>;

/** A value written with a unit in the model: `180 [s]`. */
export interface Quantity {
    readonly value: string | number;
    readonly unit: string | null;
}

export function monorepoRoot(folder: string): string {
    let candidate = resolve(folder);
    for (;;) {
        if (existsSync(join(candidate, "MODULE.bazel"))) return candidate;
        const parent = dirname(candidate);
        if (parent === candidate)
            throw new Error(`no MODULE.bazel above ${folder}`);
        candidate = parent;
    }
}

interface ExportEntry extends Element {
    readonly payload?: Element;
}

/** The elements of an export file (a JSON list of elements, each maybe wrapped in `payload`). */
export function elementsOf(path: string): Model {
    const exported = JSON.parse(readFileSync(path, "utf8")) as ExportEntry[];
    const model = new Map<string, Element>();
    for (const entry of exported) {
        const element = entry.payload ?? entry;
        model.set(element["@id"], element);
    }
    return model;
}

function bazel(repository: string, ...args: string[]): string {
    return capture("bazelisk", args, { cwd: repository });
}

function sleep(milliseconds: number): void {
    Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, milliseconds);
}

/** Runs `body` holding the lock file `path` (created exclusively), for another process of the same export to wait. */
function withLock<T>(path: string, body: () => T): T {
    for (;;) {
        try {
            closeSync(openSync(path, "wx"));
            break;
        } catch {
            if (
                existsSync(path) &&
                Date.now() - statSync(path).mtimeMs > 600_000
            )
                unlinkSync(path);
            sleep(200);
        }
    }
    try {
        return body();
    } finally {
        unlinkSync(path);
    }
}

function rglob(directory: string, suffix: string): string[] {
    const found: string[] = [];
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
        const path = join(directory, entry.name);
        if (entry.isDirectory()) found.push(...rglob(path, suffix));
        else if (entry.name.endsWith(suffix)) found.push(path);
    }
    return found.toSorted();
}

/** A digest of every input of an export: the names and content of the files, the pinned pilot, and the sources of the tool that runs it. */
function exportKey(repository: string, directory: string): string {
    const digest = createHash("sha256").update(
        process.env["SYSML_PILOT_SHA256"] ?? "",
    );
    for (const name of ["sysml-export.ts"])
        digest.update(
            readFileSync(
                join(repository, "shared", "tools", "src", "bin", name),
            ),
        );
    for (const file of rglob(directory, ".sysml")) {
        digest.update(`${relative(directory, file)}\0`);
        digest.update(readFileSync(file));
        digest.update("\0");
    }
    return digest.digest("hex");
}

let pilotCache: { tool: string; exporter: string; library: string } | undefined;

/** The exporter tool, the pilot's exporter and its library, built once per process: each bazelisk call waits for every other command on the Bazel server of the checkout. */
function pilotTools(repository: string) {
    if (pilotCache !== undefined) return pilotCache;
    const quiet = ["--noshow_progress", "--ui_event_filters=-info"];
    bazel(
        repository,
        "build",
        ...quiet,
        "//shared/tools:sysml_export",
        "@sysml_pilot//:to_json",
        "@sysml_pilot//:library.tar",
    );
    const pilot = "external/+http_archive+sysml_pilot";
    pilotCache = {
        tool: join(
            repository,
            "bazel-bin",
            "shared",
            "tools",
            "sysml_export_",
            "sysml_export",
        ),
        exporter: join(repository, "bazel-bin", pilot, "to_json"),
        library: join(
            bazel(repository, "info", "output_base").trim(),
            pilot,
            "library.tar",
        ),
    };
    return pilotCache;
}

/** The export of a directory of SysML files outside any folder's target, by the same tools. The pilot takes about half a minute a run, so the export is kept under `.cache/` by the digest of its inputs: a directory with the content of one already exported is not exported again. */
function exportDirectory(repository: string, directory: string): string {
    const folder = join(repository, ".cache", "model-exports");
    mkdirSync(folder, { recursive: true });
    const key = exportKey(repository, directory);
    const done = join(folder, `${key}.json`);
    withLock(join(folder, `${key}.lock`), () => {
        if (existsSync(done)) return;
        const { tool, exporter, library } = pilotTools(repository);
        const files = rglob(directory, ".sysml").map(
            (file) => `${file}=${relative(directory, file)}`,
        );
        const out = join(
            dirname(directory),
            `${basename(directory)}-export.json`,
        );
        const result = spawnSync(
            tool,
            [
                "--exporter",
                exporter,
                "--library",
                library,
                "--out",
                out,
                ...files,
            ],
            {
                stdio: "inherit",
                env: { ...process.env, BAZEL_BINDIR: "." },
            },
        );
        if (result.status !== 0)
            throw new Error("the export of the model failed");
        const staging = `${done}.${process.pid}.tmp`;
        copyFileSync(out, staging);
        renameSync(staging, done);
    });
    return done;
}

export interface ExportOptions {
    readonly root?: string;
    readonly build?: boolean;
    /** The path of an export already built (a test under Bazel receives it as data). */
    readonly exported?: string | null;
}

/** The elements of the model of a folder, by id: the JSON that Bazel builds as the target `model_export` of the folder's BUILD.bazel, which caches it by the content of the model's files. A `source` that is a directory outside `root` (a fixture of a test) is exported by the same tools instead. `build: false` reads the export a caller has just built with the folder's other targets. */
export function exportModel(
    source: string | null = null,
    options: ExportOptions = {},
): Model {
    if (options.exported) return elementsOf(options.exported);
    const root = resolve(
        options.root ?? process.env["MISE_PROJECT_ROOT"] ?? process.cwd(),
    );
    const repository = monorepoRoot(root);
    const pkg = relative(repository, root).split("\\").join("/");
    if (
        source !== null &&
        resolve(source) === source &&
        !resolve(source).startsWith(`${root}/`) &&
        resolve(source) !== root
    )
        return elementsOf(exportDirectory(repository, source));
    const target = `//${pkg === "" ? "" : pkg}:model_export`;
    if (options.build ?? true)
        bazel(
            repository,
            "build",
            "--noshow_progress",
            "--ui_event_filters=-info",
            target,
        );
    return elementsOf(join(repository, "bazel-bin", pkg, "model_export.json"));
}

// ---- The graph ----------------------------------------------------------------------

export function relationships(
    model: Model,
    element: Element,
    kind: string,
): Element[] {
    const found: Element[] = [];
    for (const ref of element.ownedRelationship ?? []) {
        const relationship = model.get(ref["@id"]);
        if (relationship !== undefined && relationship["@type"] === kind)
            found.push(relationship);
    }
    return found;
}

export function children(
    model: Model,
    element: Element,
    kind?: string,
): Element[] {
    const found: Element[] = [];
    for (const ref of element.ownedRelationship ?? []) {
        const relationship = model.get(ref["@id"]);
        if (
            relationship === undefined ||
            (kind !== undefined && relationship["@type"] !== kind)
        )
            continue;
        for (const child of relationship.ownedRelatedElement ?? []) {
            const owned = model.get(child["@id"]);
            if (owned !== undefined) found.push(owned);
        }
    }
    return found;
}

const target = (model: Model, ref: Ref | undefined): Element | undefined =>
    ref === undefined ? undefined : model.get(ref["@id"]);

/** The feature a `verify x` refers to, if any. */
export function referenced(
    model: Model,
    element: Element,
): Element | undefined {
    const [subsetting] = relationships(model, element, "ReferenceSubsetting");
    return subsetting === undefined
        ? undefined
        : target(model, subsetting.referencedFeature);
}

/** How a requirement is addressed: its short name (R1, R2, ..., the legacy form) or, when it has none, its name, which is its identifier. */
export function identifier(element: Element): string | undefined {
    return element.declaredShortName || element.declaredName || undefined;
}

export function isRequirement(model: Model, element: Element): boolean {
    return (
        element["@type"] === "RequirementUsage" &&
        !!identifier(element) &&
        referenced(model, element) === undefined
    );
}

const docOf = (model: Model, element: Element): string =>
    children(model, element)
        .filter((c) => c["@type"] === "Documentation")
        .map((c) => (c.body ?? "").trim())
        .join(" ");

/** The `doc` text of every requirement, by identifier. */
export function requirementDocs(model: Model): Map<string, string> {
    const docs = new Map<string, string>();
    for (const element of model.values())
        if (isRequirement(model, element))
            docs.set(identifier(element) ?? "", docOf(model, element));
    return docs;
}

/** The verification name to the identifiers of the requirements it verifies. */
export function verifications(model: Model): Map<string, Set<string>> {
    const found = new Map<string, Set<string>>();
    for (const element of model.values()) {
        if (element["@type"] !== "VerificationCaseDefinition") continue;
        const targets = new Set<string>();
        for (const objective of children(model, element, "ObjectiveMembership"))
            for (const verify of children(
                model,
                objective,
                "RequirementVerificationMembership",
            )) {
                const requirement = referenced(model, verify);
                const id =
                    requirement === undefined
                        ? undefined
                        : identifier(requirement);
                if (id !== undefined) targets.add(id);
            }
        found.set(element.declaredName ?? "", targets);
    }
    return found;
}

// ---- Metadata: fitness functions, sources, characteristics ------------------------------

function typeName(model: Model, element: Element): string | undefined {
    const [typing] = relationships(model, element, "FeatureTyping");
    return typing === undefined
        ? undefined
        : target(model, typing.type)?.declaredName;
}

const boundValue = (model: Model, feature: Element): Element | undefined =>
    children(model, feature, "FeatureValue")[0];

/** The requirement short name to the trigger of every requirement marked with `@FitnessFunction { trigger = Trigger::commit; }`. The trigger is the name of the enumeration value, or null when the marker sets none: the pilot does not report a missing trigger, so a test does. */
export function fitnessFunctions(
    model: Model,
    metadata = "FitnessFunction",
): Map<string, string | null> {
    const found = new Map<string, string | null>();
    for (const usage of model.values()) {
        if (
            usage["@type"] !== "MetadataUsage" ||
            typeName(model, usage) !== metadata
        )
            continue;
        const owner = target(model, usage.owner);
        let trigger: string | null = null;
        for (const feature of children(model, usage, "FeatureMembership")) {
            const [redefinition] = relationships(
                model,
                feature,
                "Redefinition",
            );
            const redefined =
                redefinition === undefined
                    ? undefined
                    : target(model, redefinition.redefinedFeature);
            if (redefined?.declaredName !== "trigger") continue;
            const reference = boundValue(model, feature);
            const [membership] =
                reference === undefined
                    ? []
                    : relationships(model, reference, "Membership");
            const value =
                membership === undefined
                    ? undefined
                    : target(model, membership.memberElement);
            trigger = value?.declaredName ?? null;
        }
        if (
            owner !== undefined &&
            owner["@type"] === "RequirementUsage" &&
            identifier(owner) !== undefined
        )
            found.set(identifier(owner) ?? "", trigger);
    }
    return found;
}

/** The names of the values of the enumeration definition `name`, or null when there is none. */
export function enumerationValues(
    model: Model,
    name: string,
): Set<string> | null {
    let found: Set<string> | null = null;
    for (const element of model.values())
        if (
            element["@type"] === "EnumerationDefinition" &&
            element.declaredName === name
        )
            found = new Set(
                children(model, element).flatMap((c) =>
                    c.declaredName === undefined ? [] : [c.declaredName],
                ),
            );
    return found;
}

// ---- Thresholds: numbers held in the model -------------------------------------------------
// A threshold is an attribute of a requirement bound to a literal with a unit, e.g.
// `attribute maxStartTime : ISQ::DurationValue = 180 [SI::s];`.

const LITERALS = new Set(["LiteralInteger", "LiteralRational"]);

/** The value and unit of a literal `180` or `180 [s]`; null for anything else. `180 [s]` is an OperatorExpression with operator "[" whose two parameters are bound to the literal and to a reference whose Membership points at the unit, exported as a library stub with declaredShortName "s". */
function quantity(
    model: Model,
    expression: Element | undefined,
): Quantity | null {
    if (expression === undefined) return null;
    if (LITERALS.has(expression["@type"]))
        return { value: expression.value ?? 0, unit: null };
    if (
        expression["@type"] === "OperatorExpression" &&
        expression.operator === "["
    ) {
        const [number, unit] = children(
            model,
            expression,
            "ParameterMembership",
        ).map((p) => boundValue(model, p));
        if (
            number === undefined ||
            !LITERALS.has(number["@type"]) ||
            unit === undefined
        )
            return null;
        const [membership] = relationships(model, unit, "Membership");
        const found =
            membership === undefined
                ? undefined
                : target(model, membership.memberElement);
        if (found === undefined) return null;
        return {
            value: number.value ?? 0,
            unit: found.declaredShortName ?? found.declaredName ?? null,
        };
    }
    return null;
}

/** The requirement short name to the attributes of the requirement that are bound to a literal, with or without a unit. The pilot does not check that the unit fits the attribute's quantity, so a test that reads a threshold also asserts its unit. */
export function thresholds(model: Model): Map<string, Map<string, Quantity>> {
    const found = new Map<string, Map<string, Quantity>>();
    for (const requirement of model.values()) {
        if (
            requirement["@type"] !== "RequirementUsage" ||
            identifier(requirement) === undefined
        )
            continue;
        const values = new Map<string, Quantity>();
        for (const attribute of children(
            model,
            requirement,
            "FeatureMembership",
        )) {
            if (attribute["@type"] !== "AttributeUsage") continue;
            const value = quantity(model, boundValue(model, attribute));
            if (value !== null) values.set(attribute.declaredName ?? "", value);
        }
        if (values.size > 0) found.set(identifier(requirement) ?? "", values);
    }
    return found;
}

/** The text of a literal string or the name of an enumeration value, or null. */
function featureValue(model: Model, feature: Element): string | null {
    const value = boundValue(model, feature);
    if (value === undefined) return null;
    if (value["@type"] === "LiteralString")
        return typeof value.value === "string"
            ? value.value
            : String(value.value ?? "");
    const [membership] = relationships(model, value, "Membership");
    return (
        (membership === undefined
            ? undefined
            : target(model, membership.memberElement)?.declaredName) ?? null
    );
}

/** One dictionary for every `@<metadata>` of an element of the type `kind` (a requirement by default), with the fields it sets, read as text or as the name of an enumeration value. An element with none is absent. */
export function metadataFields(
    model: Model,
    metadata: string,
    kind = "RequirementUsage",
): Map<string, Record<string, string | null>[]> {
    const found = new Map<string, Record<string, string | null>[]>();
    for (const usage of model.values()) {
        if (
            usage["@type"] !== "MetadataUsage" ||
            typeName(model, usage) !== metadata
        )
            continue;
        const owner = target(model, usage.owner);
        if (
            owner === undefined ||
            owner["@type"] !== kind ||
            identifier(owner) === undefined
        )
            continue;
        const fields: Record<string, string | null> = {};
        for (const feature of children(model, usage, "FeatureMembership")) {
            const [redefinition] = relationships(
                model,
                feature,
                "Redefinition",
            );
            const redefined =
                redefinition === undefined
                    ? undefined
                    : target(model, redefinition.redefinedFeature);
            if (redefined !== undefined)
                fields[redefined.declaredName ?? ""] = featureValue(
                    model,
                    feature,
                );
        }
        const id = identifier(owner) ?? "";
        found.set(id, [...(found.get(id) ?? []), fields]);
    }
    return found;
}

/** The `@Source` markers of the requirements (fields kind, standard, clause, stakeholder, decision, adr). */
export const sources = (model: Model, metadata = "Source") =>
    metadataFields(model, metadata);

/** The `@Characteristics` markers of the requirements (fields rationale, type, priority, risk). */
export const characteristics = (model: Model) =>
    metadataFields(model, "Characteristics");

/** `every-requirement-has-source` is the file of `everyRequirementHasSource`. */
export function kebabToCamel(stem: string): string {
    const [first = "", ...rest] = stem.split("-");
    return (
        first +
        rest
            .map(
                (word) =>
                    word.charAt(0).toUpperCase() + word.slice(1).toLowerCase(),
            )
            .join("")
    );
}

/** The requirement names of the files `<kebab-name>.sysml` under `directory` (relative to `root`); empty when the directory does not exist. */
export function namesInDirectory(root: string, directory: string): Set<string> {
    const folder = join(root, directory);
    if (!existsSync(folder) || !statSync(folder).isDirectory())
        return new Set();
    return new Set(
        rglob(folder, ".sysml").map((p) => kebabToCamel(basename(p, ".sysml"))),
    );
}

/** Every name a requirement is addressed by: its name and its short name (the legacy alias), when it has one. */
export function requirementNames(model: Model): Set<string> {
    const names = new Set<string>();
    for (const element of model.values())
        if (isRequirement(model, element))
            for (const name of [
                element.declaredName,
                element.declaredShortName,
            ])
                if (name) names.add(name);
    return names;
}

// ---- Concerns, framing, assumptions and verification methods ------------------------------------

export interface Concern {
    readonly doc: string;
    readonly stakeholders: (string | undefined)[];
}

/** The concerns declared in a package, as `concern <name> { ... stakeholder <s> : <Type>; }`. A concern a requirement declares inside itself (`frame concern x;`) is not one of these. */
export function concerns(model: Model): Map<string, Concern> {
    const found = new Map<string, Concern>();
    for (const element of model.values()) {
        if (element["@type"] !== "ConcernUsage" || !element.declaredName)
            continue;
        const owner = target(model, element.owner);
        if (owner === undefined || owner["@type"] !== "Package") continue;
        const stakeholders = relationships(
            model,
            element,
            "StakeholderMembership",
        ).map((membership) => {
            const member = target(model, membership.memberElement);
            return member === undefined ? undefined : typeName(model, member);
        });
        found.set(element.declaredName, {
            doc: docOf(model, element),
            stakeholders,
        });
    }
    return found;
}

/** What each `frame <concern>;` of a requirement refers to, by requirement identifier. null is a framing that refers to no declared concern: the form `frame concern x;` declares a new one instead of naming a concern of the model. */
export function framedConcerns(model: Model): Map<string, (string | null)[]> {
    const declared = concerns(model);
    const found = new Map<string, (string | null)[]>();
    for (const requirement of model.values()) {
        if (!isRequirement(model, requirement)) continue;
        const names: (string | null)[] = [];
        for (const membership of relationships(
            model,
            requirement,
            "FramedConcernMembership",
        )) {
            const usage = target(model, membership.memberElement);
            const [reference] =
                usage === undefined
                    ? []
                    : relationships(model, usage, "ReferenceSubsetting");
            const name =
                reference === undefined
                    ? undefined
                    : target(model, reference.referencedFeature)?.declaredName;
            names.push(name !== undefined && declared.has(name) ? name : null);
        }
        found.set(identifier(requirement) ?? "", names);
    }
    return found;
}

export interface Assumption {
    readonly name: string | undefined;
    readonly doc: string;
}

/** Every `assume constraint` of a requirement, by requirement identifier. */
export function assumptions(model: Model): Map<string, Assumption[]> {
    const found = new Map<string, Assumption[]>();
    for (const requirement of model.values()) {
        if (!isRequirement(model, requirement)) continue;
        const held: Assumption[] = [];
        for (const membership of relationships(
            model,
            requirement,
            "RequirementConstraintMembership",
        )) {
            if (membership.kind !== "assumption") continue;
            const constraint = target(model, membership.memberElement);
            if (constraint === undefined) continue;
            held.push({
                name: membership.memberName || constraint.declaredName,
                doc: docOf(model, constraint),
            });
        }
        found.set(identifier(requirement) ?? "", held);
    }
    return found;
}

/** The `@VerifiedBy { method = ...; }` of each verification; a verification with none is verified by test, the method of the others of the model. */
export function verificationMethods(model: Model): Map<string, string> {
    const marked = metadataFields(
        model,
        "VerifiedBy",
        "VerificationCaseDefinition",
    );
    const methods = new Map<string, string>();
    for (const name of verifications(model).keys())
        methods.set(name, marked.get(name)?.[0]?.["method"] || "test");
    return methods;
}
