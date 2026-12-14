// Replaced by esbuild with the version of the build (www/faro/bundle.ts).
declare const SITE_VERSION: string;

import { initFaro } from "./index.ts";

void initFaro({ app: "www", namespace: "cocreiamo", version: SITE_VERSION });
