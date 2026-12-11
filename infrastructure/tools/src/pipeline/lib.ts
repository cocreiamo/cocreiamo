// What the tasks of the pipeline share. Nothing OpenTofu prints reaches the terminal or the log of a
// job (ADR-0008): its output goes to a file, the file is encrypted with the key of the state, and
// what is printed is the result of each unit and nothing else.
import { createSign } from "node:crypto";
import {
    existsSync,
    mkdirSync,
    readdirSync,
    readFileSync,
    rmSync,
    writeFileSync,
} from "node:fs";
import { join } from "node:path";

import { type Context, refuse } from "./context.ts";

/** Every file under `directory`, in the order of their paths. */
export function* walkFiles(directory: string): Generator<string> {
    for (const entry of readdirSync(directory, {
        withFileTypes: true,
    }).toSorted((a, b) => (a.name < b.name ? -1 : 1))) {
        const path = join(directory, entry.name);
        if (entry.isDirectory()) yield* walkFiles(path);
        else yield path;
    }
}

export const outOf = (context: Context): string =>
    join(context.root, ".cache", "pipeline");

/**
 * On a runner the sign-in is the federated identity of the job (ADR-0006). On the maintainer's
 * machine it is their own, taken from gcloud for the length of the command. No file is written.
 */
export function signIn(context: Context): void {
    const { env } = context;
    if (
        (env["GOOGLE_APPLICATION_CREDENTIALS"] ?? "") === "" &&
        (env["GOOGLE_OAUTH_ACCESS_TOKEN"] ?? "") === ""
    ) {
        const token = context.exec("gcloud", ["auth", "print-access-token"]);
        if (token.status !== 0)
            refuse(token.status, "gcloud could not give an access token");
        env["GOOGLE_OAUTH_ACCESS_TOKEN"] = token.stdout.replace(/\n+$/, "");
    }
}

/** The pairs of a decrypted file of credentials: name and text of the value, as `jq` writes it. */
export function pairsOf(json: string): [string, string][] {
    const data: unknown = JSON.parse(json);
    if (data === null || typeof data !== "object" || Array.isArray(data))
        return [];
    return Object.entries(data).map(([name, value]) => [
        name,
        typeof value === "string" ? value : JSON.stringify(value),
    ]);
}

/**
 * Puts the credentials of the platforms in the environment of this command, where each provider
 * looks for its own (ADR-0005). Each is named like the variable its provider reads. The ones that
 * only read come first; "apply" then replaces them with the ones that change, which only the
 * identity that applies can decrypt. No value is printed or written to a file.
 */
export function credentials(context: Context, mode: "plan" | "apply"): void {
    const files = [join(context.root, "secrets", "plan.enc.yaml")];
    if (mode === "apply") {
        const directory = join(context.root, "secrets", "apply");
        if (existsSync(directory)) {
            files.push(
                ...readdirSync(directory)
                    .filter((name) => name.endsWith(".enc.yaml"))
                    .toSorted()
                    .map((name) => join(directory, name)),
            );
        }
    }
    for (const file of files) {
        const decrypted = context.exec("sops", [
            "decrypt",
            "--output-type",
            "json",
            file,
        ]);
        if (decrypted.status !== 0)
            refuse(
                decrypted.status,
                "a file of credentials could not be decrypted",
            );
        for (const [name, value] of pairsOf(decrypted.stdout))
            context.env[name] = value;
    }
}

const base64url = (data: Buffer | string): string =>
    Buffer.from(data).toString("base64url");

/** The key of an App: a path to a file, or the text itself (with `\n` for the line ends). */
export function pemOf(value: string): string {
    if (existsSync(value)) return readFileSync(value, "utf8");
    return value.replaceAll("\\n", "\n");
}

/** A claim signed with the key of the App, which the platform accepts only as a Bearer. */
export function signedClaim(
    pem: string,
    appId: string,
    now: Date,
    lifetime: number,
): string {
    const seconds = Math.floor(now.getTime() / 1000);
    const head = base64url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
    const body = base64url(
        JSON.stringify({
            iat: seconds - 60,
            exp: seconds + lifetime,
            iss: appId,
        }),
    );
    const signature = createSign("RSA-SHA256")
        .update(`${head}.${body}`)
        .sign(pemOf(pem));
    return `${head}.${body}.${base64url(signature)}`;
}

/** The token of the installation, which the App's claim gives. */
export async function installationToken(
    context: Context,
    lifetime: number,
): Promise<string> {
    const { env } = context;
    const claim = signedClaim(
        env["GITHUB_APP_PEM_FILE"] ?? "",
        env["GITHUB_APP_ID"] ?? "",
        context.now(),
        lifetime,
    );
    const answer = await context.fetch(
        `https://api.github.com/app/installations/${env["GITHUB_APP_INSTALLATION_ID"] ?? ""}/access_tokens`,
        {
            method: "POST",
            headers: {
                Authorization: `Bearer ${claim}`,
                Accept: "application/vnd.github+json",
            },
        },
    );
    if (!answer.ok) refuse(1, "the installation gave no token");
    const body = (await answer.json()) as { token?: unknown };
    if (typeof body.token !== "string")
        refuse(1, "the installation gave no token");
    return body.token;
}

/**
 * On a runner, puts in GH_TOKEN a token of the App whose credentials are in the environment, for
 * the calls its provider cannot make. On the maintainer's machine, their own sign-in stays.
 */
export async function githubToken(context: Context): Promise<void> {
    await appTokenInto(context, "GH_TOKEN");
}

/**
 * On a runner, puts in REST_API_BEARER a token of the App whose credentials are in the environment,
 * for the provider of the platform's interface (source-control/versions.tf), which cannot sign in as
 * an App. Without App credentials nothing is set.
 */
export async function restBearer(context: Context): Promise<void> {
    await appTokenInto(context, "REST_API_BEARER");
}

async function appTokenInto(context: Context, name: string): Promise<void> {
    const { env } = context;
    if (
        (env["GITHUB_APP_ID"] ?? "") === "" ||
        (env["GITHUB_APP_PEM_FILE"] ?? "") === ""
    )
        return;
    env[name] = await installationToken(context, 540);
}

/**
 * Encrypts the log `name` into the artifact, with the key .sops.yaml gives to that path. A log that
 * cannot be encrypted is not kept in clear anywhere.
 */
export function seal(context: Context, name: string): void {
    const out = outOf(context);
    const log = join(out, "log", `${name}.log`);
    const target = join(out, "artifact", `${name}.log.enc.json`);
    mkdirSync(join(out, "artifact"), { recursive: true });
    const sealed = context.exec(
        "sops",
        [
            "encrypt",
            "--filename-override",
            `.cache/pipeline/log/${name}.log`,
            "--input-type",
            "binary",
            "--output-type",
            "json",
            log,
        ],
        { cwd: context.root },
    );
    if (sealed.status === 0) {
        writeFileSync(target, sealed.stdout);
    } else {
        rmSync(target, { force: true });
        context.err("the log could not be encrypted and is not kept");
    }
    rmSync(log, { force: true });
}

interface ReportEntry {
    readonly Name?: unknown;
    readonly Result?: unknown;
    readonly Reason?: unknown;
}

/** The entries of Terragrunt's own report; none when there is no report or it holds nothing. */
export function reportOf(file: string): ReportEntry[] {
    if (!existsSync(file)) return [];
    const text = readFileSync(file, "utf8");
    if (text.trim() === "") return [];
    const data: unknown = JSON.parse(text);
    return Array.isArray(data) ? (data as ReportEntry[]) : [];
}

/** The result of each unit: names and outcomes, never the detail. */
export function results(context: Context): string[] {
    const file = join(outOf(context), "report.json");
    const present =
        existsSync(file) && readFileSync(file, "utf8").trim() !== "";
    if (!present) return ["no unit was run"];
    return reportOf(file).map(
        (entry) =>
            `${String(entry.Name)}: ${String(entry.Result)}${
                entry.Reason ? ` (${String(entry.Reason)})` : ""
            }`,
    );
}
