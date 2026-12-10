// The typed records of architecture/: a decision of the founder, a learning, a risk and a postmortem.
// The shape of each is written once, as the function that reads its front matter, so a record the
// shape does not accept fails with its file and its field. Each shape accepts every record the
// tree holds today; a field a record does not have is optional here.
import { loadRecord } from "../../../../shared/core/src/index.ts";
import type {
    Field,
    MarkdownRecord,
} from "../../../../shared/core/src/index.ts";
import {
    day,
    optionalString,
    optionalStringList,
    requiredString,
    stringList,
} from "./fields.ts";
import type { Data } from "./fields.ts";

export interface Decision {
    readonly id: string;
    readonly date: string;
    readonly decided: string;
    readonly words?: string;
    readonly source?: string;
    readonly supersedes: string;
    readonly appliedIn: readonly string[];
    readonly recordedBy: string;
    readonly authorises?: readonly string[];
    readonly scope?: string;
    readonly class?: string;
    readonly end?: string;
    readonly alternatives?: readonly string[];
}

export function decision(data: Data, field: Field): Decision {
    const words = optionalString(data, "words", field);
    const source = optionalString(data, "source", field);
    const authorises = optionalStringList(data, "authorises", field);
    const scope = optionalString(data, "scope", field);
    const kind = optionalString(data, "class", field);
    const end = optionalString(data, "end", field);
    const alternatives = optionalStringList(data, "alternatives", field);
    return {
        id: requiredString(data, "id", field),
        date: day(data, "date", field),
        decided: requiredString(data, "decided", field),
        supersedes: requiredString(data, "supersedes", field),
        appliedIn: stringList(data, "applied_in", field),
        recordedBy: requiredString(data, "recorded_by", field),
        ...(words === undefined ? {} : { words }),
        ...(source === undefined ? {} : { source }),
        ...(authorises === undefined ? {} : { authorises }),
        ...(scope === undefined ? {} : { scope }),
        ...(kind === undefined ? {} : { class: kind }),
        ...(end === undefined ? {} : { end }),
        ...(alternatives === undefined ? {} : { alternatives }),
    };
}

export interface Learning {
    readonly id: string;
    readonly date: string;
    readonly observedBy: string;
    readonly observed: string;
    readonly evidence: readonly string[];
    readonly proposedHome: string;
    readonly status: string;
    readonly effectivenessReview?: string;
}

export function learning(data: Data, field: Field): Learning {
    const review = optionalString(data, "effectiveness_review", field);
    return {
        id: requiredString(data, "id", field),
        date: day(data, "date", field),
        observedBy: requiredString(data, "observed_by", field),
        observed: requiredString(data, "observed", field),
        evidence: stringList(data, "evidence", field),
        proposedHome: requiredString(data, "proposed_home", field),
        status: requiredString(data, "status", field),
        ...(review === undefined ? {} : { effectivenessReview: review }),
    };
}

export interface Risk {
    readonly id: string;
    readonly title: string;
    readonly state: "open" | "closed";
    readonly owner: string;
    readonly created: string;
    readonly links: readonly string[];
}

export function risk(data: Data, field: Field): Risk {
    const state = requiredString(data, "state", field);
    if (state !== "open" && state !== "closed")
        throw field("state", "must be open or closed");
    if (requiredString(data, "type", field) !== "risk")
        throw field("type", "must be risk");
    return {
        id: requiredString(data, "id", field),
        title: requiredString(data, "title", field),
        state,
        owner: requiredString(data, "owner", field),
        created: day(data, "created", field),
        links: stringList(data, "links", field),
    };
}

export interface Postmortem {
    readonly state: "open" | "closed";
    readonly incident: string;
    readonly protection?: string;
}

/** A closed postmortem names its protection (incidentIsRecordedBeforeAnyFixAndClosedWithAProtection). */
export function postmortem(data: Data, field: Field): Postmortem {
    const state = requiredString(data, "state", field);
    if (state !== "open" && state !== "closed")
        throw field("state", "must be open or closed");
    const protection = optionalString(data, "protection", field);
    if (state === "closed" && (protection === undefined || protection === ""))
        throw field("protection", "is required when the postmortem is closed");
    return {
        state,
        incident: requiredString(data, "incident", field),
        ...(protection === undefined ? {} : { protection }),
    };
}

export const loadDecision = (file: string): MarkdownRecord<Decision> =>
    loadRecord(file, decision);
export const loadLearning = (file: string): MarkdownRecord<Learning> =>
    loadRecord(file, learning);
export const loadRisk = (file: string): MarkdownRecord<Risk> =>
    loadRecord(file, risk);
export const loadPostmortem = (file: string): MarkdownRecord<Postmortem> =>
    loadRecord(file, postmortem);
