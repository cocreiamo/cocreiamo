---
name: using-sops-key-service
description: "Use when reading, adding or replacing a value in a file encrypted with SOPS under a key of a cloud key service: how to run it, how to sign in for a decryption, how to write without reading, and what stays in clear."
metadata:
  family: technology
  paths: ".sops.yaml, **/*.enc.yaml, secrets/**"
---

# SOPS with a cloud key service

How encrypted files behave when their key is held by a cloud key service, each rule with how it is known. Where a rule gives no day, the day was 2026-11-29 or 2026-11-30 and was not recorded. The records named are of `infrastructure/`.

## Use this when

- Decrypting a file on a maintainer's machine, or being refused by the key service.
- Adding a value, a key or a new encrypted file.

## Rules

1. **Run SOPS as `mise exec -- sops`**: the tools come from mise, and outside it the command is not found. Observed.
2. **To decrypt on the maintainer's machine, give the gcloud sign-in for the length of the command**: `GOOGLE_OAUTH_ACCESS_TOKEN="$(gcloud auth print-access-token)" mise exec -- sops decrypt <file>`. Without it SOPS takes the machine's default credentials, which may be another account's, and the key service answers PermissionDenied. Observed on 2026-11-30.
3. **A value is added or replaced in a SOPS file without reading it**: `sops set <file> '["a"]["b"]' '<json value>'`. Observed on 2026-11-30.
4. **A new file is encrypted under the rule of its future path** with `sops encrypt --filename-override <path> <plain file>`. Observed on 2026-11-30. Unverified in the documentation: the pages read do not mention `--filename-override`.
5. **In a SOPS file the keys are in clear and the values encrypted**, so a key must not carry what the value hides: a subtenant is keyed by its codename. Stated by the platform team on those days; how it was verified was not recorded.
6. **A value that is also a public word cannot be added to the subtenants' file of `infrastructure/`**: a test there fails when any value of that file appears in clear anywhere in the repository, and the organization's own name does. Observed on 2026-11-30.
7. **Credentials that change things are encrypted with a key no person can use**; a person replaces such a file without being able to read it. Decided in ADR 0005 of `infrastructure/`.
8. **A `path_regex` of a creation rule matches every name the rule is meant for, and a rule that matches nothing fails silently.** The documentation says: rules are evaluated in order and the first regex that matches selects the keys; the regex is compared with the path relative to the `.sops.yaml`, and the lookup of `.sops.yaml` starts from the working directory, not from the file's directory; a rule with no `path_regex` matches everything; the configuration is ignored when KMS or PGP parameters are given on the command line. It does not say whether the regex must match the whole path (its examples mix `\.dev\.yaml$` and `.*/development/.*`), nor what happens when no rule matches: Unverified. Observed 2026-12-09: the rule for a log of the pipeline had `[a-z]+` in its `path_regex`, which matches no hyphenated name, and the log was dropped without an error. So: anchor with `^` and `$`; write the class of characters of every real name (`[a-z0-9-]+` where names are hyphenated, never `[a-z]+` for a slug); test each rule against the names it must take and one it must not, from the files that exist, in a test that was seen failing before the fix.
9. **A secret is what stops working if known**; everything else, plans included, stays public (`principles/secret-if-it-fails-when-known.md`).

## Questions to answer before proposing

- Does the command run through mise, with the sign-in of the right account?
- Can the value be written without decrypting the file?
- Does any key tell what a value hides?
- Does the `path_regex` of each rule match every name it is meant for, hyphens, digits and depth included?
- Is the value a word that appears in clear elsewhere in the repository?

## Where the result goes

The encrypted files where their repository keeps them (in `infrastructure/`: `tenants.enc.yaml` and `secrets/`); the rules of which key encrypts which path in `.sops.yaml`.

## Sources

- https://getsops.io/docs/usage/identities/config-file/: the `.sops.yaml` file, creation rules, `path_regex`, first match, lookup from the working directory. Read 2026-12-09, SOPS version v3.13.3 (latest release of 2026-07-23; the pinned version is in `mise.toml` of `infrastructure/`).
- https://getsops.io/docs/: the landing page of the documentation. Read 2026-12-09, SOPS version v3.13.3.
- https://github.com/getsops/sops: the readme: the formats and the key services SOPS supports. Read 2026-12-09, SOPS version v3.13.3.
