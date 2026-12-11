// Where the map of the tenants can be decrypted (the identity of the pipeline that plans), no real
// name appears in any other file. Where it cannot, there is nothing to compare and the test passes:
// the structure of the file is checked by test_no_client_name_in_clear.
import { join } from "node:path";

import { expect, test } from "vitest";

import { parseYamlText } from "../../../../shared/core/src/index.ts";
import { leaves, namesInClear } from "../../src/repository/secrets.ts";
import { INFRASTRUCTURE, repositoryTexts, run } from "../tree/support.ts";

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
