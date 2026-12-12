// The shapes shared by the Worker, the publishing code and the command.

/** The bucket of one site, as the publishing code uses it. */
export interface Store {
    put(key: string, body: string | Uint8Array, contentType: string): Promise<void>;
    get(key: string): Promise<string | null>;
    list(prefix: string): Promise<string[]>;
    remove(keys: string[]): Promise<void>;
}

/** One file of a built site: its path inside the site, and how to read it. */
export interface SiteFile {
    path: string;
    read(): Promise<string | Uint8Array>;
}

export type Headers = Record<string, string>;

export interface Pointer {
    version: string;
    headers: Headers;
    /** The Link value of each page that has critical assets, by the path of the page. */
    links: Record<string, string>;
}

/** What the Worker is given: the list of the sites, and one bucket per binding named in it. */
export interface Env {
    SITES?: KVNamespace;
    POINTER_TTL_MS?: number;
    [binding: string]: unknown;
}
