import { expect, test } from "vitest";

import { FileError, fieldOf } from "../../../shared/core/src/index.ts";
import { postmortem, risk } from "../src/records/records.ts";

const field = fieldOf("postmortems/x.md");

test("a closed postmortem names its protection", () => {
    expect(
        postmortem(
            { state: "closed", incident: "i", protection: "a check" },
            field,
        ).protection,
    ).toBe("a check");
    expect(postmortem({ state: "open", incident: "i" }, field).state).toBe(
        "open",
    );
});

test("a closed postmortem without a protection is refused, naming the field", () => {
    expect(() => postmortem({ state: "closed", incident: "i" }, field)).toThrow(
        FileError,
    );
    expect(() => postmortem({ state: "closed", incident: "i" }, field)).toThrow(
        /protection/,
    );
});

test("a risk is open or closed", () => {
    const data = {
        id: "a",
        title: "t",
        type: "risk",
        state: "later",
        owner: "o",
        created: "2026-12-03",
        links: [],
    };
    expect(() => risk(data, field)).toThrow(/state/);
});
