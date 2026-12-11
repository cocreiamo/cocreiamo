// The archive of a published site, whose digest is the subject of one attestation: its bytes depend
// only on the paths, the contents and the modes of the files, so anyone can rebuild it.
import { readdirSync, statSync } from "node:fs";
import { join, resolve } from "node:path";

import { create } from "tar";

/** Every path under the folder, folders before what they hold, in an order that does not depend on the disk. */
export function entriesOf(folder: string, below = ""): string[] {
    return readdirSync(join(folder, below))
        .toSorted()
        .flatMap((name) => {
            const path = below ? `${below}/${name}` : name;
            return statSync(join(folder, path)).isDirectory() ? [path, ...entriesOf(folder, path)] : [path];
        });
}

/** Write the archive of the folder to the file. */
export async function archive(folder: string, file: string): Promise<void> {
    await create(
        { file: resolve(file), cwd: resolve(folder), portable: true, mtime: new Date(0), noDirRecurse: true },
        entriesOf(folder),
    );
}
