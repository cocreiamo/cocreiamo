import { test } from "vitest";

import { exerciseBindings } from "../../bindings-test.js";

test(
    "test_every_binding_the_configuration_declares_is_the_one_the_code_uses",
    () => exerciseBindings({ tests: ["POINTER_TTL_MS"] }),
    30_000,
);
