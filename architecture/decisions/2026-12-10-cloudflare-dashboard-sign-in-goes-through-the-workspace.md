---
id: "2026-12-10-cloudflare-dashboard-sign-in-goes-through-the-workspace"
date: "2026-12-10"
decided: "The dashboard of Cloudflare is entered through the Google Workspace by single sign-on, declared as code and turned on only after the sign-in was tried, with a token kept offline that turns it off when the Workspace is down. GitHub stays outside the one identity provider as an accepted exception until 2027-12-10, with passkeys as the compensating control. Hostinger stays an open proposal: the founder did not answer it."
words: "«cloudflare ok facciamolo. github ok eccezione.»"
supersedes: none
alternatives:
  - "GitHub through the Workspace: not chosen; single sign-on of an organization needs GitHub Enterprise Cloud, and the organization is on the Team plan. The founder: «github ok eccezione»."
  - "The client of the Google sign-in from the encrypted files of the repository (ADR-0005), as for every other credential: not chosen for this one; the files of the applying credentials are decrypted only at apply, and a saved plan made without the value would apply an empty secret, because the platform's identity provider takes the secret in an attribute that is not write-only. Secret Manager is read by both identities, which already decrypt the state that holds it."
  - "A recovery token kept encrypted in the repository: not chosen; reading it needs Google, which is what has failed when it is needed."
  - "Turn the connector on in the first apply: not chosen; the platform refuses to enable it before the domain is verified, and a sign-in not yet tried could lock the founder out."
applied_in:
  - "infrastructure/access/access.tf"
  - "infrastructure/bootstrap/sign-in-client.tf"
  - "infrastructure/secrets/token-permissions"
  - "infrastructure/configured-by-hand.yaml"
  - "infrastructure/docs/runbooks/dashboard-sign-in.md"
  - "shared/compliance/controls_own.cue"
  - "shared/compliance/exceptions.cue"
  - "shared/compliance/schema.cue"
  - "shared/tools/src/lib/compliance.ts"
recorded_by: copilot
---

## Context

The control "every administrator signs in through one identity provider" has a part for each console: Google Cloud, Cloudflare, GitHub and Hostinger. The copilot proposed single sign-on for Cloudflare, free on every plan since 2025, an exception for GitHub, and for Hostinger to link the Workspace account with an exception for what it cannot enforce. The founder answered the first two on 2026-12-10.

Undo: a pull request sets `enforced = false` in `infrastructure/access/` and the connector stops refusing passwords; the exception ends by itself on 2027-12-10 or is removed from `shared/compliance/exceptions.cue`.

## Decision

1. **Cloudflare.** The identity provider of Zero Trust is the Google Workspace of the company domain; the single sign-on connector of the dashboard covers the company domain, verified by a TXT record the unit writes from the code the platform gives. All three are code (`infrastructure/access/`), and the platform's tokens gain the permissions of the connector and of the identity providers (`infrastructure/secrets/token-permissions`).
2. **The one step of the founder in Google.** Google has no interface that creates an OAuth client of a web application, so the client made on 2026-11-28 is kept: the founder adds a new secret to it in the Google Cloud console and uploads the client's file as a version of the secret `cloudflare-sign-in-client` of Secret Manager, which the plan and the apply of the unit read. The value passes through no session and no repository (`infrastructure/docs/runbooks/dashboard-sign-in.md`).
3. **Turned on in two steps.** The connector is created off; after the domain is verified and the founder tried the sign-in, a pull request turns it on. The part of the control is met from that pull request, with its test.
4. **The way back in.** Cloudflare offers no administrator exempt from single sign-on; it names a token with the one permission "SSO Connector Edit" as the plan for a lockout. The founder creates it and keeps it offline with the recovery codes; with it, one call turns the connector off and the password and second factor work again (the break-glass rule of `2026-12-09-every-automatic-block-has-a-break-glass-for-the-owners`).
5. **GitHub: an accepted exception** of its part of the control, owned by the founder, until 2027-12-10, with passkeys on every sign-in as the compensating control (`every-sign-in-to-an-organization-system-needs-multi-factor-authentication`). The compliance model now records an exception of one part, so the items stay unmet while another part is open and are counted as excepted only when every other part is met.
6. **Hostinger: open.** The proposal stays a pending part of the control, unanswered.
