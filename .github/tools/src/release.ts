// The steps of the release of an image that were shell: sign in to the registry with the token of the run,
// copy the image by its digest, name the image the attestations are about, and sign it keylessly.
import { FileError, capture, stream } from "../../../shared/core/src/index.ts";

import { outputLine } from "./output.ts";

const imagePattern = /^ghcr\.io\/cocreiamo\/[a-z0-9]+(?:[._/-][a-z0-9]+)*$/;

/** The digest a source image is named by: the part after `@`. */
export function digestOf(source: string): string {
    const at = source.lastIndexOf("@");
    if (at === -1 || !/^sha256:[0-9a-f]{64}$/.test(source.slice(at + 1))) {
        throw new FileError(
            "input",
            "source",
            "is not an image named by its digest",
        );
    }
    return source.slice(at + 1);
}

/** The target image without its tag. */
export function nameOf(target: string): string {
    const colon = target.lastIndexOf(":");
    const name = colon === -1 ? target : target.slice(0, colon);
    if (!imagePattern.test(name))
        throw new FileError(
            "input",
            "target",
            "is not an image of the organization",
        );
    return name;
}

export function describeImage(source: string, target: string): string {
    return (
        outputLine("digest", digestOf(source)) +
        outputLine("name", nameOf(target))
    );
}

/** Signs in to the registry with the token of the run; the password goes in by the standard input, never by an argument. */
export function loginTo(
    program: "skopeo" | "docker",
    token: string,
    actor: string,
): void {
    capture(
        program,
        ["login", "ghcr.io", "--username", actor, "--password-stdin"],
        { input: token },
    );
}

export function copyImage(source: string, target: string): void {
    stream("mise", ["run", "releases:copy", "--", source, target]);
}

export function signImage(reference: string): void {
    stream("cosign", ["sign", "--yes", reference]);
}
