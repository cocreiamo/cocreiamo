import {
    type BrowserConfig,
    getWebInstrumentations,
    initializeFaro,
} from "@grafana/faro-web-sdk";
import { TracingInstrumentation } from "@grafana/faro-web-tracing";

import { buildConfig } from "./config.ts";

const ENVIRONMENT_PATH = "/env/environment";

async function environment(): Promise<string | undefined> {
    try {
        const response = await fetch(ENVIRONMENT_PATH, { cache: "no-store" });
        return response.ok ? await response.text() : undefined;
    } catch {
        return undefined;
    }
}

export async function initFaro({
    app,
    namespace,
    version,
}: {
    app: string;
    namespace?: string;
    version: string;
}): Promise<unknown> {
    const config = buildConfig({
        app,
        namespace,
        version,
        environment: await environment(),
    });
    return initializeFaro({
        ...config,
        beforeSend: config.beforeSend as NonNullable<
            BrowserConfig["beforeSend"]
        >,
        instrumentations: [
            ...getWebInstrumentations({
                captureConsole: config.captureConsole,
            }),
            new TracingInstrumentation(),
        ],
    });
}
