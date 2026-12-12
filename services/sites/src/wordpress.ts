// The plans of the WordPress road of a project of an organization: build, check and pack the theme;
// then, around the copy of the compiled files, what runs over ssh on the server. A plan is data, so a
// test reads it; bin/wordpress.ts is the only place that starts anything.

/** A step of a plan: one program, its arguments one by one, where it runs. */
export interface Step {
    readonly program: string;
    readonly args: readonly string[];
    readonly cwd?: string;
    readonly input?: string;
    /** What is shown in the log: never an argument that is a secret. */
    readonly label: string;
}

/** `before` the copy of the compiled files, or `after` it. */
export type Phase = "before" | "after";

export const SECRETS = ["SERVER_IP", "SSH_PORT", "SSH_USER", "SERVER_SSH_KEY", "DEPLOY_PATH"] as const;
export type Secrets = Record<(typeof SECRETS)[number], string>;

const FAULT = (field: string, rule: string): Error => new Error(`${field} ${rule}`);

/** What the deploy takes from the pack: the stylesheets and the minified scripts, relative to the folder of the project. */
export function packedFiles(theme: string, scripts: readonly string[]): string[] {
    const base = `${theme}/theme`;
    return [`${base}/style.css`, `${base}/style-editor.css`, ...scripts.map((script) => `${base}/js/${script}`)];
}

export interface BuildInput {
    /** The folder of the theme, relative to `cwd` of the plan. */
    readonly theme: string;
    /** The PHP files of the theme, relative to its folder. */
    readonly phpFiles: readonly string[];
    /** The folder of the project, where the steps run. */
    readonly project: string;
}

export function buildPlan(input: BuildInput): Step[] {
    const theme = `${input.project}/${input.theme}`;
    return [
        { label: "Install the theme dependencies", program: "npm", args: ["ci", "--no-audit", "--no-fund"], cwd: theme },
        { label: "Production build", program: "npm", args: ["run", "production"], cwd: theme },
        ...input.phpFiles.map((file): Step => ({ label: `Lint ${file}`, program: "php", args: ["-l", file], cwd: theme })),
    ];
}

export interface PackInput {
    readonly project: string;
    readonly theme: string;
    /** Where the pack is written. */
    readonly output: string;
    /** The minified scripts the build produced, relative to `<theme>/theme/js`: found after the build, never before. */
    readonly scripts: readonly string[];
}

/** The step that packs what the build wrote. */
export function packPlan(input: PackInput): Step {
    if (input.scripts.length === 0) throw FAULT("scripts", "is empty: the build of a theme always writes some *.min.js");
    return {
        label: "Pack the compiled assets",
        program: "tar",
        args: ["czf", input.output, ...packedFiles(input.theme, input.scripts)],
        cwd: input.project,
    };
}

/** A path on the server that is put between single quotes in a remote command: no quote and no line break. */
export function quotedPath(value: string): string {
    if (/['\n\r\0]/.test(value) || value === "") throw FAULT("DEPLOY_PATH", "must be a non-empty path with no quote and no line break");
    return value;
}

/** A branch name safe to put in a remote command. */
export function branchName(value: string): string {
    if (!/^[A-Za-z0-9._/-]+$/.test(value)) throw FAULT("branch", "must hold only letters, digits, dots, dashes, underscores and slashes");
    return value;
}

export function parseBoolean(field: string, value: string | undefined): boolean {
    if (value === "true") return true;
    if (value === "false") return false;
    throw FAULT(field, `must be exactly "true" or "false", not ${JSON.stringify(value)}`);
}

export function parsePhase(value: string | undefined): Phase {
    if (value === "before" || value === "after") return value;
    throw FAULT("phase", `must be exactly "before" or "after", not ${JSON.stringify(value)}`);
}

const composerScript = `set -e
cd "$1"
if command -v composer &>/dev/null; then
  composer install --no-dev --optimize-autoloader --no-interaction
else
  php -r "copy('https://getcomposer.org/installer','composer-setup.php');"
  php composer-setup.php --quiet
  rm composer-setup.php
  php composer.phar install --no-dev --optimize-autoloader --no-interaction
  rm -f composer.phar
fi
`;

export interface DeployInput {
    /** The folder of the theme, relative to the deploy path (composer runs there). */
    readonly theme: string;
    readonly secrets: Secrets;
    readonly composer: boolean;
    /** The branch the server pulls. */
    readonly branch: string;
    /** The file of the private key written for the run. */
    readonly keyFile: string;
}

export function deployPlan(phase: Phase, input: DeployInput): Step[] {
    const { SERVER_IP, SSH_PORT, SSH_USER, DEPLOY_PATH } = input.secrets;
    const path = quotedPath(DEPLOY_PATH);
    const branch = branchName(input.branch);
    // The host key is trusted at the first connection, as the rsync action does by default: the runner is new every time.
    const ssh = (label: string, ...rest: string[]): Step => ({
        label,
        program: "ssh",
        args: ["-i", input.keyFile, "-p", SSH_PORT, "-o", "StrictHostKeyChecking=accept-new", `${SSH_USER}@${SERVER_IP}`, ...rest],
    });
    if (phase === "after") {
        return [
            ssh(
                "Flush the WordPress caches",
                `cd '${path}'; wp cache flush || true; wp rewrite flush || true; wp litespeed-purge all 2>/dev/null || true`,
            ),
        ];
    }
    return [
        ssh("Pull the sources on the server", `set -e; cd '${path}'; git fetch origin ${branch}; git reset --hard origin/${branch}`),
        ...(input.composer
            ? [
                  {
                      ...ssh("Install the PHP dependencies on the server", "bash", "-s", "--", `${path}/${input.theme}`),
                      input: composerScript,
                  },
              ]
            : []),
    ];
}
