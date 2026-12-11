---
id: "2026-12-09-google-workspace-is-the-only-identity-provider"
date: "2026-12-09"
decided: "Google Workspace is the only identity provider of the organization, with passkeys wherever possible. Keycloak exists only inside anima."
words: "«si»"
supersedes: none
alternatives:
  - "A second identity provider for the organization: not chosen, one provider is one place to secure, with one recovery path."
  - "Passwords with a second factor: not chosen where a passkey is possible, passkeys resist phishing."
authorises: []
scope: ""
class: ""
end: ""
applied_in:
  - "infrastructure/configured-by-hand.yaml"
recorded_by: copilot
---

The words were said in Italian on 2026-12-09.

It follows [identity, secrets and certificates](2026-12-03-identity-secrets-and-certificates.md), which keeps the identity provider of a brand inside anima and has administrators use Cloudflare Access with Google; this record states the same for the organization itself.

## Undo

A later decision of the founder supersedes this one.
