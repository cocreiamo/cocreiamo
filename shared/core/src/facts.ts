// The names of the facts as types: a site, a repository, an Environment or a client that is not
// in shared/facts is a compile error where it is used.
import { facts } from "./generated/facts.ts";

export type SiteId = keyof typeof facts.sites;
export type RepositoryName = keyof typeof facts.repositories;
export type EnvironmentName = keyof typeof facts.environments;
export type ClientCodename = keyof typeof facts.clients;
export type SecretSetName = keyof typeof facts.secretSets;

/** The secrets of a set, as the tuple a command reads through `requireEnv`. */
export function secretsOf<S extends SecretSetName>(
    set: S,
): (typeof facts.secretSets)[S] {
    return facts.secretSets[set];
}
export { facts };
