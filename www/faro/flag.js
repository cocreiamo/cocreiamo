// The feature flag of the collector: on unless TELEMETRY is "off".
export const telemetryOn = (env) =>
    env.TELEMETRY?.trim().toLowerCase() !== "off";

// The headers of the site for a state of the flag: with the collector off, the policy allows no connection.
export function headersFor(headers, on) {
    if (on) return headers;
    const policy = headers["Content-Security-Policy"].replace(
        /connect-src [^;]+/,
        "connect-src 'none'",
    );
    return { ...headers, "Content-Security-Policy": policy };
}
