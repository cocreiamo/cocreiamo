---
name: using-cloudflare-tokens
description: "Use when creating, reading or changing a Cloudflare API token or its permissions, when a token of the platform lacks a permission, or when a unit creates tokens: the calls, the three tokens and what each may do, the forms of a resource and the names of the permission groups."
metadata:
  family: technology
  paths: "**/*.tf, secrets/token-permissions, wrangler.jsonc"
---

# Cloudflare tokens

How tokens owned by an account behave, which token does what on the platform and how a unit creates tokens, each rule with how it is known. Where a rule gives no day, the day was 2026-11-29 or 2026-11-30 and was not recorded. The keys of the storage are `skills/using-cloudflare-r2/SKILL.md` (the last four rules there).

## Use this when

- A call is refused for a missing permission, or a token needs one more.
- Writing the policies of a token, by the interface or in a unit.
- A plan or an apply is refused by Cloudflare for a missing permission.
- Writing a unit that creates a Cloudflare token.

## Rules

1. **The calls on a token owned by an account**, under `/accounts/{id}/tokens`: `GET /verify` returns the id of the calling token; `GET /{token_id}` returns its policies; `PUT /{token_id}` requires `name` and `policies` (optional: `condition`, `expires_on`, `not_before`, `status`) and is treated as a full replacement (Unverified in the documentation, which does not say whether it replaces; observed in rule 3); `GET /permission_groups?name=<url-encoded name>` gives the id and the scopes of a permission group (`name` and `scope` are filters and must be URL-encoded). Read in the vendor's documentation on 2026-12-09 (https://developers.cloudflare.com/api/resources/accounts/subresources/tokens/ and its pages for update and permission groups); `GET /verify` returns the id, the status and the dates of the calling token.
2. **`PUT /accounts/{id}/tokens/{token_id}/value` rolls the secret of the token**: never call it by mistake. Read in the vendor's documentation on 2026-11-30 (same page).
3. **A permission is added to a Cloudflare token by reading it, sending it back whole with one policy more, and reading it again.** The body is `{name, status, policies: [{effect, resources, permission_groups: [{id}]}]}`, plus `condition`, `expires_on` and `not_before` when the token has them, because the PUT replaces everything (rule 1). Observed on 2026-11-30, twice: the permission was added, nothing was lost and the token's value did not change.
4. **The forms of a resource in a policy of a Cloudflare token.** One account: `{"com.cloudflare.api.account.<ACCOUNT>": "*"}`. All zones of an account: `{"com.cloudflare.api.account.<ACCOUNT>": {"com.cloudflare.api.account.zone.*": "*"}}`. One bucket: `{"com.cloudflare.edge.r2.bucket.<ACCOUNT>_default_<BUCKET>": "*"}`. Read in the vendor's documentation on 2026-12-09 (https://developers.cloudflare.com/fundamentals/api/how-to/create-via-api/, which gives the account and zone forms, and https://developers.cloudflare.com/r2/api/tokens/, which gives the bucket form `com.cloudflare.edge.r2.bucket.<ACCOUNT_ID>_<JURISDICTION>_<BUCKET>`, `default` without a jurisdiction); the account and bucket forms were observed working. The all-zones form is documented; what is Unverified is that it sufficed: used in a token whose zone permission then did not suffice to attach custom domains (`skills/using-cloudflare-workers/SKILL.md`, rule 3).
5. **A permission group of Cloudflare is found by its name as the interface lists it**: "Account API Tokens Read", "Workers R2 Storage Write", "Workers R2 Storage Bucket Item Write", "Workers Scripts Read", "Workers Scripts Write", "Workers Routes Write", "Account Settings Read" were each found by name. Observed. The dashboard says "Edit" where the interface says "Write" (read in the vendor's documentation, 2026-12-09). The documentation says to reference a group by its `id`, because the name is cosmetic and may change: find the id by name, then use the id.
6. **Reading Cloudflare tokens or permission groups needs "Account API Tokens Read"**; without it the answer is "Unauthorized to access requested resource". Observed.
7. **The platform holds three Cloudflare tokens**: one that reads, one that applies and never creates or changes a token, and one that changes tokens and nothing else. So the token that changes resources cannot widen itself. The rule is requirement R42 of `infrastructure/`, with its procedure in `docs/runbooks/secrets.md` there.
8. **A missing permission of the reading or the applying Cloudflare token is a line in `secrets/token-permissions`**, given by the pipeline before it applies with the token that changes tokens, never added in the console and never from the bootstrap (whose sign-in cannot decrypt that token). Same requirement and runbook as rule 7.
9. Unverified: **a Cloudflare token created by another token may not manage tokens.** Verified on 2026-11-01 in a previous repository, recorded earlier, and to verify again before a design rests on it.
10. **In `cloudflare_account_token`, `policies[].resources` is a JSON-encoded string**, not a map: encode the forms of rule 4. Observed on 2026-11-30.
11. **The `value` of a `cloudflare_account_token` is in the state**, so the state of a unit that creates tokens is a secret. Observed on 2026-11-30.
12. **A unit creates Cloudflare tokens through a provider alias configured with a variable marked `ephemeral`, given only at apply time**, while its plans run with the reading token. Observed on 2026-11-30 with OpenTofu 1.13.10: the tokens were created. A saved plan does not keep an ephemeral variable (`skills/using-opentofu-terragrunt/SKILL.md`, rule 6).

## Questions to answer before proposing

- Is the change a full replacement that carries every policy and field the token had?
- Is the permission group named as the interface names it, and was it found by name?
- Does the resource use a form observed working, or the unverified one?
- Is this token allowed to change, and by whom (rule 7)?
- Which of the three tokens makes this call, and may it?
- Is the missing permission added as a line of the file, not in the console?
- Does the plan of the unit run without the token that changes tokens?

## Where the result goes

The permissions of the platform's tokens in `secrets/token-permissions` of `infrastructure/`; a token of a product in a unit there, asked for with a work record (`agents/platform.md`).

`secrets/token-permissions` and the units of `infrastructure/`; a request from a product is a work record for it (`agents/platform.md`).

## Sources

- https://developers.cloudflare.com/api/resources/accounts/subresources/tokens/: the endpoints of account tokens. Read 2026-12-09, Cloudflare API version none (hosted service).
- https://developers.cloudflare.com/api/resources/accounts/subresources/tokens/methods/update/: required and optional fields of the update. Read 2026-12-09, Cloudflare API version none (hosted service).
- https://developers.cloudflare.com/api/resources/accounts/subresources/tokens/subresources/permission_groups/methods/list/: filters and fields of permission groups. Read 2026-12-09, Cloudflare API version none (hosted service).
- https://developers.cloudflare.com/api/resources/accounts/subresources/tokens/methods/verify/: what verify returns. Read 2026-12-09, Cloudflare API version none (hosted service).
- https://developers.cloudflare.com/fundamentals/api/how-to/create-via-api/: the forms of a resource, groups by id. Read 2026-12-09, Cloudflare API version none (hosted service).
- https://developers.cloudflare.com/r2/api/tokens/: the form of a bucket resource. Read 2026-12-09, Cloudflare API version none (hosted service).
