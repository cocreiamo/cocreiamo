import { getWebInstrumentations, initializeFaro } from "@grafana/faro-web-sdk";
import { TracingInstrumentation } from "@grafana/faro-web-tracing";

import { buildConfig } from "./config.js";

const ENVIRONMENT_PATH = "/env/environment";

async function environment() {
    try {
        const response = await fetch(ENVIRONMENT_PATH, { cache: "no-store" });
        return response.ok ? await response.text() : undefined;
    } catch {
        return undefined;
    }
}

export async function initFaro({ app, namespace, version }) {
    return initializeFaro({
        ...buildConfig({
            app,
            namespace,
            version,
            environment: await environment(),
        }),
        instrumentations: [
            ...getWebInstrumentations(),
            new TracingInstrumentation(),
        ],
    });
}
