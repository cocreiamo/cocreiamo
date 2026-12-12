import { expect, test } from "vitest";

import { flagConfiguration, isOn } from "../../core/src/flags.ts";

test("a declared flag takes its default, and a context that names it overrides it", async () => {
    expect(await isOn("www-telemetry")).toBe(true);
    expect(await isOn("www-telemetry", { "www-telemetry": " OFF " })).toBe(
        false,
    );
    expect(await isOn("www-telemetry", { "www-telemetry": "maybe" })).toBe(
        true,
    );
});

test("a flag declared off is off unless a context turns it on", () => {
    const [config] = Object.values(
        flagConfiguration({ unfinished: { default: false } }),
    );
    expect(config?.defaultVariant).toBe("off");
    expect(config?.contextEvaluator({})).toBe("off");
    expect(config?.contextEvaluator({ unfinished: "on" })).toBe("on");
});
