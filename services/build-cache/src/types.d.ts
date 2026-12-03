// The shapes shared by the Worker and its tests. The settings of the Worker
// (`Env`) are generated from wrangler.jsonc by `npm run types`.

/** One repository that may write the cache: an entry of writers.json. */
export interface Writer {
    repository: string;
    repository_id: string;
    repository_owner_id: string;
    /** The workflow files of its default branch whose jobs may write. */
    workflow_refs: string[];
    /** The reusable workflows a job of those files may be defined by. */
    reusable_workflow_refs: string[];
}

/** What a job that may write is answered. */
export interface Answer {
    accessKeyId: string;
    secretAccessKey: string;
    sessionToken: string;
    endpoint: string;
    bucket: string;
    expiresAt: string;
}

/** Gives the key that verifies a token: the hosting platform's, or the tests' own. */
export type Keys = import("jose").JWTVerifyGetKey;
