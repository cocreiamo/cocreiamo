// The scan of the infrastructure's misconfigurations, reported to code scanning: the image of the version
// pinned in mise.toml, by digest, because the action that wraps it installs the tool through a second action
// the organization does not allow.
import { stream } from "../../../shared/core/src/index.ts";

export function trivyArguments(image: string, workspace: string): string[] {
    return [
        "run",
        "--rm",
        "--volume",
        `${workspace}:/work`,
        "--workdir",
        "/work",
        image,
        "config",
        "--format",
        "sarif",
        "--output",
        "trivy.sarif",
        "--exit-code",
        "1",
        "--skip-dirs",
        "infrastructure/.cache",
        "--ignorefile",
        "infrastructure/.trivyignore",
        "infrastructure",
    ];
}

export function scanConfiguration(image: string, workspace: string): void {
    stream("docker", trivyArguments(image, workspace));
}
