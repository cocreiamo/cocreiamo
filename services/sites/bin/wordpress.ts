#!/usr/bin/env node
// wordpress build <project> <theme> <output>      install, build, lint and pack the theme of a WordPress project
// wordpress deploy <theme> <before|after> <composer> <branch>
//                                                  the steps over ssh, on each side of the copy of the compiled files;
//                                                  `before` also unpacks the artifact where the copy reads it
//
// The secrets of the Environment of the project come from the environment: SERVER_IP, SSH_PORT, SSH_USER,
// SERVER_SSH_KEY, DEPLOY_PATH.

import { chmodSync, mkdirSync, readdirSync, writeFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";

import { spawnSync } from "../../../shared/core/src/process.ts";
import {
    SECRETS,
    buildPlan,
    deployPlan,
    packPlan,
    parseBoolean,
    parsePhase,
    type Secrets,
    type Step,
} from "../src/wordpress.ts";

function runSteps(steps: readonly Step[]): void {
    for (const step of steps) {
        console.log(`==> ${step.label}`);
        const result = spawnSync(step.program, [...step.args], {
            stdio: step.input === undefined ? "inherit" : ["pipe", "inherit", "inherit"],
            ...(step.cwd === undefined ? {} : { cwd: step.cwd }),
            ...(step.input === undefined ? {} : { input: step.input }),
        });
        if (result.status !== 0) throw new Error(`${step.label} failed${result.error ? `: ${result.error.message}` : ""}`);
    }
}

/** The PHP files under `directory`, relative to it, without the dependencies. */
function findPhp(directory: string, relative = ""): string[] {
    const found: string[] = [];
    for (const entry of readdirSync(join(directory, relative), { withFileTypes: true })) {
        if (entry.name === "node_modules" || entry.name === "vendor") continue;
        const path = join(relative, entry.name);
        if (entry.isDirectory()) found.push(...findPhp(directory, path));
        else if (entry.name.endsWith(".php")) found.push(path);
    }
    return found.toSorted();
}

function secrets(): Secrets {
    const missing = SECRETS.filter((name) => !process.env[name]);
    if (missing.length > 0) throw new Error(`not set: ${missing.join(", ")}`);
    return Object.fromEntries(SECRETS.map((name) => [name, process.env[name] ?? ""])) as Secrets;
}

const [command, ...rest] = process.argv.slice(2);
try {
    if (command === "build") {
        const [project, theme, output] = rest;
        if (!project || !theme || !output) throw new Error("build needs the project, the theme and the output file");
        runSteps(buildPlan({ project, theme, phpFiles: findPhp(join(project, theme)) }));
        // The scripts exist only after the production build: they are looked for here, never before it runs.
        const scripts = readdirSync(join(project, theme, "theme", "js")).filter((name) => name.endsWith(".min.js")).toSorted();
        runSteps([packPlan({ project, theme, output, scripts })]);
    } else if (command === "deploy") {
        const [theme, phaseText, composerText, branch] = rest;
        if (!theme) throw new Error("deploy needs the theme");
        const phase = parsePhase(phaseText);
        const composer = parseBoolean("composer", composerText);
        const given = secrets();
        if (phase === "before") {
            const unpacked = join(process.env["GITHUB_WORKSPACE"] ?? process.cwd(), "unpacked");
            mkdirSync(unpacked, { recursive: true });
            runSteps([
                {
                    label: "Unpack the build",
                    program: "tar",
                    args: ["xzf", join(process.env["RUNNER_TEMP"] ?? "/tmp", "built", "built.tgz"), "-C", unpacked],
                },
            ]);
        }
        const ssh = join(homedir(), ".ssh");
        mkdirSync(ssh, { recursive: true, mode: 0o700 });
        const keyFile = join(ssh, "deploy");
        writeFileSync(keyFile, `${given.SERVER_SSH_KEY}\n`, { mode: 0o600 });
        chmodSync(keyFile, 0o600);
        runSteps(deployPlan(phase, { theme, secrets: given, composer, branch: branch || "main", keyFile }));
    } else {
        throw new Error("usage: wordpress build <project> <theme> <output> | wordpress deploy <theme> <before|after> <composer> <branch>");
    }
} catch (error) {
    console.error(error instanceof Error ? error.message : String(error));
    process.exit(1);
}
