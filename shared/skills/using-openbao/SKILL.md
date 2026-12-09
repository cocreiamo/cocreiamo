---
name: using-openbao
description: "Use when writing or debugging a secret store on OpenBao: declarative self-initialization stanzas, first-start failures, the static seal and unattended unseal, the database secrets engine against PostgreSQL, the PKI engine and closing a certificate role, running the container unprivileged."
metadata:
  family: technology
  paths: "**/openbao/**, **/openbao*.hcl, **/secrets/**"
---

# Using OpenBao

How OpenBao behaves when run. What a product wants of its secrets is its own design. Observed on 2026-11-27 and 2026-11-28 with OpenBao 2.7.3 (and PostgreSQL 18.7 for the database engine) in a product repository, unless a rule says otherwise. Declaring its mounts and roles from OpenTofu is `skills/using-opentofu-terragrunt/SKILL.md`.

## Use this when

- Writing or changing `initialize` stanzas, the seal or the audit settings.
- Making it start, unseal and configure itself with no human.
- Handing out database credentials, or issuing certificates.
- Choosing the storage of the secret store.

## Rules

1. **Declare the setup as `initialize` stanzas.** `initialize "<name>" { request "<name>" { operation, path, data } }`; stanzas run in file order with a root token that is revoked afterwards; a value comes from the environment (`password = { eval_type = "string", eval_source = "env", env_var = "NAME", require_present = true }`) or a file (`eval_source = "file"` and `path`, for a policy); the page on self-initialization does not document that syntax (read 2026-12-09), so it is observed, not documented. The page does say that stanzas and requests run in file order, names match `^[A-Za-z_][A-Za-z0-9_-]*$`, a request has `allow_failure` (default false), and an auto-unseal is required. One file declared policies from files, AppRole with a fixed role id and a custom secret id from the environment, a KV mount, a PKI mount with a root authority and a server role, and the database secrets mount with a connection and a role.
2. **Validate the stanzas before shipping them.** Not: expecting a failed self-initialization to be retryable; there is no rollback, a failure leaves the storage unusable and the server refuses to unseal ("self-initialization failed: refusing to unseal"); start again from empty storage.
3. **Empty the storage before a start unless the first start is recorded as completed, and record it once the server answers.** An abrupt stop in the first start leaves one of three states, none repaired by the server: the key ring written and the seal configuration not (it never unseals); initialised and self-initialization not marked as started (it skips it for good and serves without the declared mounts and logins); marked as started and not finished (it refuses to unseal). Observed on 2026-11-28 in the pinned source (`internal/command/server.go`, `internal/vault/self_init.go`) by holding the write of each key with a trigger on the storage table and killing there. The listener starts only after self-initialization returns, so a healthy server whose storage was empty at this start has completed it. Not: relying on "runs once, on empty storage" to make a first start repeatable.
4. **The stanzas run once, on empty storage, and are not reconciled later:** a changed stanza does not reach an existing installation. What a configurator converges (policies, engines, roles) is outside the stanzas.
5. **Use an auto-unseal seal:** `seal "static" { current_key_id = "..." current_key = "file:///.../unseal.key" }` with a 32-byte key; after a restart, and after re-creating the container on the same volume, it came back unsealed. Not: self-initialization with a manual unseal, which it does not support; a static key on the same volume does not protect data at rest. With auto-unseal there are no recovery keys, and a warning at every start is not a fault.
6. **Declare the database connection with `verify_connection = false`,** so the database need not be up at first start. The page of the PostgreSQL plugin does not mention `verify_connection` (read 2026-12-09); Unverified there.
7. **Create dynamic database users that never block a drop.** Creation `CREATE ROLE "{{name}}" WITH LOGIN PASSWORD '{{password}}' VALID UNTIL '{{expiration}}' IN ROLE <group>;` then `ALTER ROLE "{{name}}" SET role TO '<group>';` so objects belong to the group; revocation `SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE usename = '{{name}}';` then `DROP ROLE IF EXISTS "{{name}}";`. The management role needs `CREATEROLE`, ADMIN OPTION on the group role, `CONNECT` and `pg_signal_backend`. Not: dynamic users for a service that cannot reload its password; use a static role. After `rotate-root` only the secret store knows the management password.
8. **Restrict a PKI role to subdomains of one domain:** `allowed_domains`, `allow_subdomains = true`, `allow_bare_domains = false`, `allow_localhost = false`; it refused the bare domain, other domains and `localhost`.
9. **A role that issues certificates is closed field by field (the defaults named were observed; the PKI API page returned no content on 2026-12-09) and tested for what it must refuse, not only for what it signs.** State every field that decides what it signs, so that nothing rests on a default: names (`allow_localhost` defaults to permitted and admits `localdomain`; `allow_wildcard_certificates` defaults to permitted), IP names (`allowed_ip_sans_cidr`: an empty list allows every address), the end of validity (`not_after_bound` defaults to `permit`: a request may carry its own `not_after` up to the authority's own end, ten years or more, past a `max_ttl` that only cuts a requested `ttl`), the start (`not_before_bound`), the key usage flags (`client_flag` defaults to true), and the kinds the role must not sign (URIs, other names, serial numbers, user ids: empty lists allow none). For every restriction whose default permits, keep a case that fails when the restriction is removed: a case the real store must refuse for that restriction's reason, asserted on the refusal's own words, or, for usage flags, a read of the issued certificate. A refusal for another reason passes with the restriction deleted, which is how a first version of such a test proved nothing. A restriction whose default already restricts is still declared and listed in the test as "declared, not separately exercised, because ...". Only fields the store reads belong in a declaration (`allow_token_displayname` is not writable). The OpenTofu provider's resource lacks several of these arguments, so write the role as a generic endpoint. A role made on empty storage is not changed on an installation that exists. Source: a review on 2026-11-29 that found a role believed closed still signed a local-domain name and any end date.
10. **A snapshot of `sys/storage/raft/snapshot` applies only to integrated storage.** With the database server as storage the backup is the database's. Restoring a snapshot (spike, 2026-11-27) needed `sudo` and the same seal key. Not: a snapshot as the backup of a secret store on other storage.
11. **Run the container unprivileged with all capabilities dropped;** it did so in the spike.
12. **Issuing a certificate and rotating a management password are API calls after start,** not declarative; audit devices use the `audit` stanza, not self-initialization.
13. **Give a configurator its own machine authentication in a stanza file beside the main configuration,** mounted in the configuration directory, on its own mount, with the credential as an environment variable. Without it the configurator cannot log in.
14. Unverified: a cloud key-management seal (cloud seals are external plugins fetched as images, read in the documentation), its PostgreSQL storage backend, and the agent sidecar's behaviour with consumers (read only).

## Questions to answer before proposing

- Is anything precious in the secret store before the first start has succeeded?
- Does the change need to reach an existing installation, given that stanzas run once?
- Who rotates the secret and who reloads it?
- Where does the seal key live, relative to the data?
- What did you run, and what did you only read?

## Where the result goes

The setup to the secret store's configuration in the repository; limits found to its register of gaps. Related skills: `using-keycloak`, `using-opentofu-terragrunt`, `using-quadlet`.

## Sources

- https://openbao.org/docs/configuration/self-init/: `initialize` stanzas: when they run, the root token, failure, order, names, and the auto-unseal requirement. Read 2026-12-09, OpenBao version 2.7.3 (v2.7.3 is also the latest release, 2026-11-19).
- https://openbao.org/docs/configuration/seal/static/: the static seal: `current_key_id`, `current_key` with `file://` or `env://`, 32-byte AES-256 key, rotation, and its caveats. Read 2026-12-09, OpenBao version 2.7.3 (v2.7.3 is also the latest release, 2026-11-19).
- https://openbao.org/docs/secrets/databases/postgresql/: the PostgreSQL database plugin: configuration and creation statements; not `verify_connection` nor the management role privileges. Read 2026-12-09, OpenBao version 2.7.3 (v2.7.3 is also the latest release, 2026-11-19).
- https://api.github.com/repos/openbao/openbao/releases/latest: the latest release tag. Read 2026-12-09, OpenBao version 2.7.3 (v2.7.3 is also the latest release, 2026-11-19).
