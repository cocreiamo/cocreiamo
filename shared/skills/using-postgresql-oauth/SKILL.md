---
name: using-postgresql-oauth
description: "Use when writing or debugging token logins to PostgreSQL: pg_hba.conf oauth rules, the pg_oidc_validator module, a test client that connects with a bearer token through libpq, what the validator really checks, what the log says, TLS for the server and the trust anchors of validator and client."
metadata:
  family: technology
  paths: "**/pg_hba.conf, **/postgresql.conf, **/pg_oidc_validator/**, **/database/**"
---

# Using PostgreSQL oauth, libpq and pg_oidc_validator

How PostgreSQL's `oauth` authentication, libpq and the token validator module behave when run. What a product allows its users to do is its own design. Observed on 2026-11-27 and 2026-11-28 with PostgreSQL 18.7 and pg_oidc_validator 1.1.0 in a product repository, unless a rule says otherwise; other versions are unverified. The token's issuer is `skills/using-keycloak/SKILL.md`.

## Use this when

- Writing or changing an `oauth` line in `pg_hba.conf`, or the validator's settings.
- Building `pg_oidc_validator` into an image.
- Writing a test or script that must log in with a token already in hand.
- Reading the server log to find out why a token login was refused.
- Alerting on `FATAL` lines of the database server, or switching TLS on.

## Rules

1. **Build the validator from the pinned source, never from the nightly package:** `make USE_PGXS=1 && make USE_PGXS=1 install` in a PostgreSQL 18 image with a C++23 compiler; 0 errors over 20 sessions. Not: the nightly package; it was an older version and logged "could not find block containing chunk" at the end of the first session.
2. **Name the module in `oauth_validator_libraries`** (the validator's own README names only this setting; `shared_preload_libraries` was also set in the spike and the README does not say it is needed: Unverified:); `pg_oidc_validator.authn_field` picks the claim used as identity (default `sub`; `email` and `preferred_username` were used, the second for tokens of people and applications alike).
3. **Write one access rule per role:** `host all <role> all oauth issuer=<url> scope="<scope>" delegate_ident_mapping=1`. A token holding the scope may log in as that role; a token without it is refused; a role with no rule gets "no pg_hba.conf entry"; `session_user` is the shared role and `system_user` is `oauth:<identity>`. Not: expecting the requested role to be checked against the token; the validator never looks at it, the role comes only from the `scope` of the matching rule.
4. **Never write a rule without a scope.** Not: expecting an empty `scope` to refuse; with no required scope every valid token is authorized (the validator's README: `scope=""` "disables scope validation"; PostgreSQL's documentation lists `scope` as a required `pg_hba.conf` option and does not say what an empty value means).
5. **Grant role scopes only to the database's own client.** Not: expecting the audience to be checked; it is not, and a token issued to another client of the same issuer opened a session.
6. Unverified: **a token without `exp` is refused.** Expiry is checked only if the claim is present.
7. **Log in with a token already in hand through libpq's `PQsetAuthDataHook` and `PQAUTHDATA_OAUTH_BEARER_TOKEN`.** PostgreSQL's own test client `src/test/modules/oauth_validator/oauth_hook_client` does it (`oauth_hook_client --token TOKEN CONNINFO`; read, not run); a client of a few lines (written and run in a spike, 2026-11-27) did too: a hook that for `type == PQAUTHDATA_OAUTH_BEARER_TOKEN` sets `req->token` from an environment variable, else calls `PQdefaultAuthDataHook`. Not: a connection parameter for a token; libpq has only the device flow built in.
8. **Pass `oauth_issuer=<url> oauth_client_id=<id>` even when a hook supplies the token.** Not: expecting the hook to make them unnecessary; the client fails with "server requires OAuth authentication, but oauth_issuer and oauth_client_id are not both set".
9. **Give the client an https issuer and no debug mode.** With an https issuer the hook client logged in with no `PGOAUTHDEBUG`; the hook supplies the token, so the client never contacts the issuer and needs no trust anchor. Not: `PGOAUTHDEBUG=UNSAFE` for a plain-HTTP issuer; it was needed only while the issuer was plain HTTP (libpq refused "OAuth discovery URI ... must use HTTPS"), and it also switches on traffic printing and a replaced CA list.
10. **Read the log with `log_connections = 'all'`.** The line `connection authenticated: identity="..." method=oauth` appears for successes and scope refusals, with "Authorization failed because of scope mismatch. Required scopes: ... Received scopes: ...". Not: expecting a useful message for the other refusals; a wrong issuer logs "claim value does not match expected value", a token signed by an unpublished key "wrong algorithm", a tampered token "failed to verify signature", none with an identity; diagnose with the issuer's discovery document and a decoded token. The statement log carries only the role: join it with the `connection authenticated` line of the session.
11. **Make alerts on `FATAL` ignore the discovery round.** Every token login first logs `FATAL: OAuth bearer authentication failed`, then the client retries ("retrying connection with new bearer token").
12. **Do not rely on `pg_ident.conf` to map the identity.** With `delegate_ident_mapping=1` the validator's "authorized" is the only gate and `pg_ident.conf` is skipped (read in `auth-oauth.c`); core records the identity even when the token is not authorized.
13. **A new database is open to everyone by default;** close it with a rule of your own. Not: expecting `CONNECT` to be refused on a new database.
14. **Give ADMIN OPTION when `CREATEROLE` must change another role's password.** `CREATEROLE` alone is not enough (PostgreSQL 18.7). Names beginning with `pg_` are reserved and `pg_read_all_data`, `pg_write_all_data`, `pg_monitor` and `pg_signal_backend` are predefined roles that cannot log in themselves (read in the documentation).
15. **How the validator decides** (read in the pinned source): required scopes are the rule's `scope` split on spaces; received scopes are the union of the token's `scp` and `scope` claims; authorized means received includes required; it checks the issuer against the rule's `issuer` and the signature against the issuer's published keys.
16. **Switch TLS on by a reload after the secret store signed a certificate request:** the key is made in memory, only a signing request is sent to the authority and `ssl.conf` is included once the certificate exists; token logins over TLS then worked, and the same reload renews the certificate with no restart.
17. **Make the cluster in a temporary directory and rename it:** `initdb` into `cluster.tmp` and `mv` to `cluster`, so a kill during the first start leaves no half-made cluster.
18. **The validator trusts no certificate authority you can name: it has no setting for one.** Read in the pinned source (`src/http_client.cpp`): it uses libcurl with its compiled-in system store, sets no CA option, and does not read `CURL_CA_BUNDLE`. With a public https issuer behind a private authority and no override, token logins failed with "OAuth bearer authentication failed".
19. **Give the validator the identity provider's own address, and make the provider publish its keys there.** `pg_oidc_validator.discovery_url_override` (reloadable) replaces where the discovery document is fetched; the token's `iss` is still checked against the issuer of the access rule. The keys are fetched from the `jwks_uri` inside that document, so the provider must publish it at the same internal address (Keycloak: `--hostname-backchannel-dynamic=true`, `skills/using-keycloak/SKILL.md`). With the override and without the flag the document's `jwks_uri` was the public one and the login failed; with both, logins of applications and of people (device flow) succeeded, even with the proxy stopped. Not: the override alone. Limit: the validator trusts whatever answers on that address and follows the key-set address it names, so only the product's own parts may run where that address leads.
20. **A person who logs in with the device flow needs the authority's certificate in the system trust store, or a publicly trusted certificate on the entry.** libpq chooses trust anchors from the system store only; its CA-file variable (`PGOAUTHCAFILE`) is honoured only in the unsafe debug mode (`libpq-oauth/oauth-curl.c`, read on 2026-11-28). Unverified: a device-flow login by libpq itself against a private authority installed in the system store.

## Questions to answer before proposing

- Which scope does each rule require, and who may obtain it?
- Which client may obtain a role scope, given that the audience is not checked?
- How will a refused login be diagnosed, given the generic messages?
- Does an alert count the `FATAL` of the discovery round as normal?
- What did you run, and what did you only read in the source?

## Where the result goes

The rules and the build to the database server's directory in the repository; limits found to its register of gaps. Related skills: `using-keycloak`, `using-openbao`.

## Sources

- https://www.postgresql.org/docs/18/auth-oauth.html: the pg_hba.conf options issuer, scope, map and delegate_ident_mapping, and what the validator must do; it does not say whether the audience or the expiry is checked. Read 2026-12-09, PostgreSQL version 18.
- https://www.postgresql.org/docs/18/libpq-oauth.html: oauth_issuer, oauth_client_id, PQsetAuthDataHook, PQAUTHDATA_OAUTH_BEARER_TOKEN, PGOAUTHDEBUG=UNSAFE, PGOAUTHCAFILE and the device flow. Read 2026-12-09, PostgreSQL version 18.
- https://github.com/percona/pg_oidc_validator: authn_field, discovery_url_override, oauth_validator_libraries, the C++23 build requirement and scope="" disabling scope validation; it says nothing of audience or certificate authorities. Read 2026-12-09, pg_oidc_validator version none (the vendored source follows its main branch).
