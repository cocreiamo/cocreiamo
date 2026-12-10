// The handover gives a credential through stdin only: the value is on no command line and in no output.
import { generateKeyPairSync } from "node:crypto";

import { expect } from "vitest";

import { handover, parseHandovers } from "../../src/pipeline/handover.ts";
import { fake, OPAQUE, variant } from "./support.ts";

const { privateKey } = generateKeyPairSync("rsa", {
    modulusLength: 2048,
    privateKeyEncoding: { type: "pkcs8", format: "pem" },
    publicKeyEncoding: { type: "spki", format: "pem" },
});

function handing(line: string, env: Record<string, string> = {}) {
    const f = fake({
        env: {
            GITHUB_APP_ID: "1",
            GITHUB_APP_PEM_FILE: privateKey,
            GITHUB_APP_INSTALLATION_ID: "2",
            MY_KEY: OPAQUE,
            ...env,
        },
        answer: () => ({ body: { token: "installation-token" } }),
    });
    f.write("secrets/apply/MY_KEY.enc.yaml");
    f.write("secrets/handovers", `${line}\n`);
    return f;
}

variant(
    "test_the_handover_gives_a_credential_through_stdin_only",
    async () => {
        const f = handing("MY_KEY anima promote");
        expect(await handover(f.context)).toBe(0);
        expect(f.printed).toContain("MY_KEY: handed to promote of anima");
        expect(f.callsOf("gh")).toEqual([
            "gh secret set MY_KEY --repo cocreiamo/anima --env promote",
        ]);
        const gh = f.calls.find((c) => c.program === "gh");
        expect(gh?.options.input).toBe(OPAQUE);
        const everything = [
            ...f.printed,
            ...f.errors,
            ...f.calls.map((c) => c.line),
            ...f.fetched.map((x) => x.url + JSON.stringify(x.init)),
        ].join("\n");
        expect(everything).not.toContain(OPAQUE);
    },
    () => {
        // A line that would put the value in the arguments is no handover.
        expect(() =>
            parseHandovers(`MY_KEY anima promote OTHER ${OPAQUE}`),
        ).toThrow();
    },
);

variant(
    "test_the_handover_gives_a_credential_through_stdin_only_another_name",
    async () => {
        const f = handing("MY_KEY anima - OTHER_NAME");
        expect(await handover(f.context)).toBe(0);
        expect(f.callsOf("gh")).toEqual([
            "gh secret set OTHER_NAME --repo cocreiamo/anima",
        ]);
    },
    () => {
        expect(parseHandovers("MY_KEY anima promote")[0]?.as).toBe("MY_KEY");
        expect(parseHandovers("MY_KEY anima - OTHER_NAME")[0]?.as).toBe(
            "OTHER_NAME",
        );
    },
);

const REFUSED = [
    "MY_KEY anima promote OTHER extra", // a fifth field
    "my_key anima promote", // name not in capitals
    "MY_KEY anima promote lower", // `as` not in capitals
    "MY_KEY Anima promote", // repository in capitals
    "MY_KEY anima/x promote", // a path, not a repository
    "MY_KEY anima Promote", // Environment in capitals
    "MY_KEY anima", // no Environment
];

variant(
    "test_the_handover_gives_a_credential_through_stdin_only_line",
    async () => {
        for (const line of REFUSED) {
            const f = handing(line);
            expect(await handover(f.context), line).toBe(1);
            expect(f.errors).toContain("not a handover: refused");
            expect(f.callsOf("gh")).toEqual([]);
        }
    },
    () => {
        expect(parseHandovers("MY_KEY anima promote")).toHaveLength(1);
    },
);

variant(
    "test_the_handover_gives_a_credential_through_stdin_only_no_file",
    async () => {
        const f = handing("OTHER_KEY anima promote", { OTHER_KEY: "v" });
        expect(await handover(f.context)).toBe(1);
        expect(f.errors.join()).toContain("not a credential of secrets/apply/");
        expect(f.callsOf("gh")).toEqual([]);
    },
    async () => {
        const f = handing("MY_KEY anima promote");
        expect(await handover(f.context)).toBe(0);
    },
);

variant(
    "test_the_handover_gives_a_credential_through_stdin_only_not_decrypted",
    async () => {
        const f = handing("MY_KEY anima promote", { MY_KEY: "" });
        expect(await handover(f.context)).toBe(1);
        expect(f.errors.join()).toContain("not a credential of secrets/apply/");
        expect(f.callsOf("gh")).toEqual([]);
    },
    async () => {
        const f = handing("MY_KEY anima promote", { MY_KEY: "x" });
        expect(await handover(f.context)).toBe(0);
    },
);

variant(
    "test_the_handover_gives_a_credential_through_stdin_only_empty_list",
    async () => {
        const f = handing("");
        f.write("secrets/handovers", "# only a comment\n\n");
        expect(await handover(f.context)).toBe(0);
        expect(f.printed).toContain("nothing to hand over");
        expect(f.callsOf("gh")).toEqual([]);
        expect(f.callsOf("sops")).toEqual([]);
    },
    async () => {
        const f = handing("MY_KEY anima promote");
        await handover(f.context);
        expect(f.printed).not.toContain("nothing to hand over");
    },
);

variant(
    "test_the_handover_gives_a_credential_through_stdin_only_failure",
    async () => {
        const f = fake({
            env: {
                GITHUB_APP_ID: "1",
                GITHUB_APP_PEM_FILE: privateKey,
                GITHUB_APP_INSTALLATION_ID: "2",
                MY_KEY: OPAQUE,
            },
            answer: () => ({ body: { token: "t" } }),
            respond: (call) =>
                call.program === "gh" ? { status: 1 } : undefined,
        });
        f.write("secrets/apply/MY_KEY.enc.yaml");
        f.write("secrets/handovers", "MY_KEY anima promote\n");
        expect(await handover(f.context)).toBe(1);
        expect(f.errors).toContain(
            "MY_KEY: could not be handed to promote of anima",
        );
        expect(f.errors.join()).not.toContain(OPAQUE);
    },
    async () => {
        const f = handing("MY_KEY anima promote");
        expect(await handover(f.context)).toBe(0);
        expect(f.errors).toEqual([]);
    },
);

variant(
    "test_the_handover_gives_a_credential_through_stdin_only_signed_claim",
    async () => {
        const f = handing("MY_KEY anima promote");
        await handover(f.context);
        const [sent] = f.fetched;
        expect(sent?.url).toContain(
            "api.github.com/app/installations/2/access_tokens",
        );
        const headers = sent?.init?.headers as Record<string, string>;
        expect(headers["Authorization"]).toMatch(
            /^Bearer [\w-]+\.[\w-]+\.[\w-]+$/,
        );
    },
    async () => {
        const f = handing("");
        f.write("secrets/handovers", "# nothing\n");
        await handover(f.context);
        expect(f.fetched).toEqual([]);
    },
);
