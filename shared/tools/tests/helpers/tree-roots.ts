import { resolve } from "node:path";

/** The `shared/` folder, and the root of the monorepo that holds it. */
export const SHARED = resolve(import.meta.dirname, "../../..");
export const MONOREPO = resolve(SHARED, "..");
