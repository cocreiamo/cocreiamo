import { isOn } from "../../shared/core/src/flags.ts";

// The feature flag of the collector, `www-telemetry` of shared/facts/flags.cue, read through OpenFeature:
// on unless the build sets TELEMETRY to "off".
export const telemetryOn = (
    env: Readonly<Record<string, string | undefined>>,
): Promise<boolean> =>
    isOn("www-telemetry", { "www-telemetry": env["TELEMETRY"] ?? "" });

// The headers of the site for a state of the flag: with the collector off, the policy allows no connection.
export type Headers = Readonly<Record<string, string>>;

export function headersFor(headers: Headers, on: boolean): Headers {
    if (on) return headers;
    const policy = (headers["Content-Security-Policy"] ?? "").replace(
        /connect-src [^;]+/,
        "connect-src 'none'",
    );
    return { ...headers, "Content-Security-Policy": policy };
}
