import { test } from "vitest";

import { exerciseBindings } from "../../bindings-test.ts";

test(
    "test_every_binding_the_configuration_declares_is_the_one_the_code_uses",
    () => exerciseBindings({ tests: ["TEST_MIGRATIONS"] }),
    30_000,
);
