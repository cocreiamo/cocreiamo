import { posix } from "node:path";

/** `realpath -sm`: the path made absolute from the working directory and its `.` and `..` resolved by text, never by the file system. */
export function realpathLike(
    path: string,
    cwd: string = process.cwd(),
): string {
    return posix.resolve(cwd, path);
}
