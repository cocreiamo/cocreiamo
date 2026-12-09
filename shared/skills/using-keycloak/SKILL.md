---
name: using-keycloak
description: "Use when writing or debugging an identity provider built on Keycloak: the issuer URL and host name, production mode behind a TLS-terminating proxy, the first administrator, granting a scope per user through realm roles, realm import, health checks in its image, its database password, test tokens, client credentials and the administration scope."
metadata:
  family: technology
  paths: "**/keycloak/**, **/access/**, **/realm*.json"
---

# Using Keycloak

How Keycloak behaves when run. What a product wants of its identity provider is its own design. Observed on 2026-11-27 and 2026-11-28 with Keycloak 26.8.2 in a product repository, unless a rule says otherwise; other versions are unverified. The OpenTofu provider used to declare its realm is `skills/using-opentofu-terragrunt/SKILL.md`; accepting its tokens in a database is `skills/using-postgresql-oauth/SKILL.md`.

## Use this when

- Setting the issuer a token carries, or debugging an "issuer mismatch".
- Running it in production mode behind a proxy, or giving it its first administrator.
- Declaring which user may obtain which scope.
- Importing or changing a realm.
- Writing a health check or a start order for its container.
- Connecting it to a database whose credentials change.
- Getting tokens in a test, or calling its administration interface.

## Rules

1. **Set `KC_HOSTNAME` to the full public URL: scheme, host and port.** A request carrying the public name gave a discovery document and tokens with that URL plus the realm path as issuer. Not: the host name alone, because the issuer changes with the port. Not: expecting the issuer to be the configured URL whatever name the request used, in development mode: it defaults to a hostname that follows the request (`hostname-strict` false), so a request by the published address `127.0.0.1:<port>` gave tokens with that address as issuer and a database refused them ("claim value does not match expected value"). Production mode requires either `--hostname` or `--hostname-strict=false` to be set explicitly (the vendor's page of 2026-12-09); with `hostname` set `hostname-strict` is ignored, and with the full URL set then the discovery document and tokens of requests by the public name, the published address and an unrelated name all carried the public URL as issuer.
2. **With `--hostname-backchannel-dynamic=true` only the back-channel URLs (key set, token endpoint) follow the request; the issuer and the tokens' `iss` stay the public URL.** Use it when a validator must read the keys over a loopback address. A back-channel URL is used only by a caller that reached the provider already; a client asking through a proxy by another host name gets back-channel URLs on that name, which misleads only that client. Not: the flag with a provider that clients reach directly.
3. **Run production mode behind a TLS-terminating proxy as `start --optimized`.** Options fixed at build time (`--db=postgres`, `--health-enabled=true`) go to `kc.sh build` in the image; at run time `--hostname=<public URL>`, `KC_HTTP_ENABLED=true`, `KC_HTTP_HOST=127.0.0.1`, `--proxy-headers=forwarded --proxy-trusted-addresses=127.0.0.1/32`, `KC_DB_URL`, `KC_DB_USERNAME`, `KC_DB_PASSWORD`. Without a proxy in front leave `--proxy-headers` unset: headers set by a client would be trusted. The vendor's page says every address is trusted by default and that the proxy should overwrite, not append, the forwarded headers, and prefers re-encryption to edge termination. A forged `Forwarded` or `X-Forwarded-*` header sent through the proxy changed no address in the discovery document, while the same header sent from the loopback straight to the provider did (the provider trusts the loopback, as configured).
4. **A temporary administrator is a service account made at the first start only.** `KC_BOOTSTRAP_ADMIN_CLIENT_ID` and `KC_BOOTSTRAP_ADMIN_CLIENT_SECRET` create it when the master realm does not exist; later starts ignore them (the pinned upgrade guide). The configurator makes its own client in the master realm and deletes the temporary one with a `DELETE` of the client, which removes its service account; afterwards the temporary client got no token and no user was marked `is_temporary_admin`. Not: the user listing to find service accounts; it leaves them out, so read each client's service-account user.
5. **Grant a scope per user declaratively with five parts together:** realm roles; client scopes with the attribute `include.in.token.scope = "true"`; realm-level `scopeMappings`, each tying a client scope to a realm role; the client lists those scopes under `optionalClientScopes`; users hold the realm roles. A scope name with a colon (`app:readonly`) is accepted.
6. **Check the `scope` claim of a decoded token in a test.** A scope assigned to the client is dropped silently from the token of a user who lacks the mapped role, and the request does not fail. A scope not assigned to the client at all is refused with `invalid_scope`.
7. **Health check with bash on the management port, and startup on the realm.** The image has neither `curl` nor `nc`: enable health (`KC_HEALTH_ENABLED=true`) and use `bash -c "exec 3<>/dev/tcp/127.0.0.1/9000 && printf 'GET /health/ready HTTP/1.0\r\n\r\n' >&3 && grep -q UP <&3"`. In production mode the main port answers 503 while the server bootstraps, after its readiness endpoint is already up (observed on 2026-11-28): the startup check asks for `/realms/master` on the main port and expects 200; liveness stays on the readiness endpoint. The management endpoint answers 400 to a request with no `Host` header once its host is set, so the health command sends `Host: 127.0.0.1`.
8. **Order its unit after the database server and the preparation of its role.** It exits when its database is not reachable. Not: relying on a restart policy to wait; the start order is declared.
9. **Give it a static database role with a password that exists before it starts.** Not: a short-lived credential; Keycloak does not reload its database password while running and the credential cuts it off.
10. **Change the realm through the configurator, not through import.** Not: expecting `--import-realm` to apply a changed file; it imports only when the realm does not exist. Do not use `keycloak-config-cli` beside another tool that owns roles: by default it skips a file whose checksum is unchanged, and in full management mode beside another configurator it deleted that configurator's roles.
11. **Get test tokens with the password grant against a client with direct access grants enabled.** Create identities with a required action to set a password and no credential (`required_actions = ["UPDATE_PASSWORD"]`), so no password sits in a declared file.
12. **An application authenticates as itself with client credentials and requests the scope of its roles itself.** The scopes are optional client scopes of its client, so a request without the scope gets none. Set the client secret write-only (`client_secret_wo`) so that it stays out of the state.
13. **A token validator that must identify both people and applications reads `preferred_username`, not the e-mail,** because a client's service account has none. A person's token of the device flow (scope `readwrite`, a scripted browser) opened a session over TLS, and the provider marks its cookies `Secure` although the public URL is plain HTTP, so a scripted client must send them anyway. Unverified: a person's token for scopes other than `readwrite`.
14. **A client of ours needs the client scope `kc-admin-api` to call the administration interface.** Not: a token that holds the admin role only; it is refused with 401 (the pinned upgrade guide says so). Observed on 2026-11-28.
15. Unverified: tokens issued by a realm other than the one of the spikes.

## Questions to answer before proposing

- What does the issuer look like when the port or the public name changes?
- Which realm role grants the scope, and which client may request it?
- How does a test prove the scope reached the token?
- Which tool owns the realm's roles, and is there exactly one?
- Does anything in the unit depend on a database password that rotates?
- Who trusts which forwarded header?

## Where the result goes

The settings to the unit and the image of the provider in the repository; the realm to the configurator's declarations; the limits found to the repository's register of gaps. Related skills: `using-postgresql-oauth`, `using-opentofu-terragrunt`, `using-quadlet`.

## Sources

- https://www.keycloak.org/server/hostname: hostname as full URL, hostname-strict, hostname-backchannel-dynamic, dev and production mode. Read 2026-12-09, Keycloak version 26.8.2.
- https://www.keycloak.org/server/reverseproxy: proxy-headers, proxy-trusted-addresses, edge termination, trusting forwarded headers. Read 2026-12-09, Keycloak version 26.8.2.
- https://www.keycloak.org/server/containers: kc.sh build, start --optimized, build options in the image, no package manager in it. Read 2026-12-09, Keycloak version 26.8.2.
- https://www.keycloak.org/server/management-interface: management port 9000 and its host. Read 2026-12-09, Keycloak version 26.8.2.
- https://www.keycloak.org/observability/health: health endpoints, health-enabled as a build option. Read 2026-12-09, Keycloak version 26.8.2.
- https://www.keycloak.org/server/importExport: --import-realm skips a realm that exists. Read 2026-12-09, Keycloak version 26.8.2.
- https://www.keycloak.org/server/bootstrap-admin-recovery: the temporary admin service account made only at the first start. Read 2026-12-09, Keycloak version 26.8.2.
- https://www.keycloak.org/docs/latest/upgrading/index.html: the Admin REST API needs the kc-admin-api scope or answers 401 (first 100000 characters read). Read 2026-12-09, Keycloak version 26.8.2.
