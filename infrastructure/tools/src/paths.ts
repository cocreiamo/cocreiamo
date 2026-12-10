// Where the folder and the monorepo are, from the place of this file: the same whichever the directory a command runs from.
import { resolve } from "node:path";

/** The folder `infrastructure/` of the monorepo. */
export const INFRASTRUCTURE = resolve(import.meta.dirname, "../..");
/** The root of the monorepo, which holds what spans the folders. */
export const MONOREPO = resolve(INFRASTRUCTURE, "..");
