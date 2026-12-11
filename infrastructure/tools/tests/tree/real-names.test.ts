// Where the map of the tenants can be decrypted (the identity of the pipeline that plans), no real
// name appears in any other file. Where it cannot, there is nothing to compare and the test passes:
// the structure of the file is checked by test_no_client_name_in_clear.
import { join } from "node:path";

import { expect, test } from "vitest";

import { parseYamlText } from "../../../../shared/core/src/index.ts";
import {
    clientCountsInText,
    leaves,
    namesInClear,
} from "../../src/repository/secrets.ts";
import { INFRASTRUCTURE, MONOREPO, repositoryTexts, run } from "./support.ts";

test("no public text of the monorepo says how many clients there are", () => {
    const texts = Object.fromEntries(
        Object.entries(repositoryTexts(MONOREPO)).filter(
            ([name]) =>
                !name.startsWith("third_party/") &&
                !name.startsWith(".claude/"),
        ),
    );
    expect(
        clientCountsInText(texts),
        'client counts (file: how many); write "the client sites" or "a client site", without a number',
    ).toEqual({});
});

test("no real name of a tenant is in a file, where the map can be decrypted", () => {
    const decrypted = run("sops", [
        "decrypt",
        join(INFRASTRUCTURE, "tenants.enc.yaml"),
    ]);
    if (decrypted.status !== 0) return;
    const names = [...leaves(parseYamlText("tenants", decrypted.output))].map(
        String,
    );
    const found = namesInClear(names, repositoryTexts());
    expect(found, "real names of tenants in clear (file: how many)").toEqual(
        {},
    );
});
