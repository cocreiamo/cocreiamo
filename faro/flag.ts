// The collector is on unless the build sets TELEMETRY to "off".
export const telemetryOn = (
    env: Readonly<Record<string, string | undefined>>,
): Promise<boolean> => Promise.resolve(env["TELEMETRY"]?.trim().toLowerCase() !== "off");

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
