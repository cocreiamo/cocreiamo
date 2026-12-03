---
name: using-cloudflare-r2
description: "Use when a Worker, a workflow or a unit stores objects on Cloudflare R2: how a bucket is reached, its limits and prices, its name on the network, the edge cache in front of it, its lifecycle rules, and the credentials that read or write it (the S3 keys and temporary credentials limited to a prefix)."
metadata:
  family: technology
  paths: "wrangler.jsonc, **/*.tf, .github/workflows/**"
---

# Cloudflare R2

How the object storage behaves and what its credentials can be limited to, each rule with how it is known. Where a rule gives no day, the day was 2026-11-29 or 2026-11-30 and was not recorded. The Worker in front of it is `skills/using-cloudflare-workers/SKILL.md`; the tokens of the platform's interface and their permissions are `skills/using-cloudflare-tokens/SKILL.md`.

## Use this when

- Choosing how subtenants or products share buckets, or estimating what storage costs.
- Giving a bucket a name on the network, or declaring its lifecycle in a unit.
- A workflow, a tool or a service writes to a bucket through the S3 interface.
- Deciding whether subtenants or products can share a bucket and still be kept apart.

## Rules

1. **A Worker reaches an R2 bucket only through a binding declared when it is deployed**; it cannot choose a bucket by name at run time, and a Worker takes about 5,000 bindings. So one bucket per subtenant means a deploy to add a subtenant. Read in the vendor's documentation on 2026-11-30 (https://developers.cloudflare.com/r2/api/workers/workers-api-reference/; the count on the limits page of D1, whose address was not recorded).
2. **R2 does not charge for data read out.** Free each month: 10 GB stored, 1 million class A operations (writes) and 10 million class B operations (reads); beyond that, 0.015 USD per GB-month, 4.50 USD per million class A and 0.36 USD per million class B. Read in the vendor's documentation on 2026-11-30 (https://developers.cloudflare.com/r2/pricing/); read it again before relying on a figure.
3. **Egress decides where a store read by hosted runners lives**: a cloud bucket elsewhere charges for every gigabyte read out to the hosting platform's runners, and R2 does not (rule 2). This decided ADR 0015 of `cocreiamo/infrastructure`.
4. **A single PUT to R2 through the S3 interface takes up to about 5 GiB**. Read in the vendor's documentation on 2026-11-30 (https://developers.cloudflare.com/r2/platform/limits/).
5. **On a bucket's custom domain the path is the object key, and nothing else is offered**: a missing object answered 404, the root answered 404 and could not be listed, and an anonymous PUT was refused. Observed on 2026-11-30.
6. **A custom domain of a bucket answers 403 "error code: 1014" just after creation, while its certificate is pending**; minutes later it served. Observed on 2026-11-30: wait before reading the 403 as a defect.
7. **The edge caches by file extension by default**, so an object with no extension is not cached unless a cache rule says so; a cached 404 lasts 3 minutes by default. Read in the vendor's documentation (https://developers.cloudflare.com/cache/concepts/default-cache-behavior/).
8. **In `cloudflare_r2_bucket_lifecycle`, every rule declares both `delete_objects_transition` and `abort_multipart_uploads_transition`.** The platform returns the rules sorted by their id and returns both transitions for every rule, so a rule that declares only one of them shows as a change at every plan; declaring both gave a clean plan. Observed on 2026-11-30 with the provider cloudflare/cloudflare 5.29.0. How to tell such a change from drift is `skills/using-opentofu-terragrunt/SKILL.md`, rule 7.
9. **`max_age` of a lifecycle transition is in seconds.** Observed on 2026-11-30 with the same provider. Unverified: what the age counts from.
10. **An R2 API token can be scoped to one bucket, not to a key prefix.** A long-lived credential therefore separates writers by bucket only. Read in the vendor's documentation on 2026-11-30 (https://developers.cloudflare.com/r2/api/tokens/).
11. **For the S3 interface of R2, the access key id is the id of the token and the secret access key is the SHA-256 of the token's value.** Read in the vendor's documentation on 2026-11-30 (same page); observed working on 2026-11-30, with a site published through the S3 interface.
12. **Temporary credentials of R2, derived from a parent token, can be limited to prefixes and to single actions.** They can be signed locally, with no call to the platform. Read in the vendor's documentation on 2026-11-30 (https://developers.cloudflare.com/r2/api/s3/temporary-credentials/).
13. **A locally signed temporary credential of R2 is a JWT, HS256, signed with the parent's secret access key.** Its claims: `bucket`; `actions` or `scope`; `paths.prefixPaths` or `paths.objectPaths`; `sub`, the account id; `iss`, the parent's access key id; `aud`, `<account>.r2.cloudflarestorage.com`; `iat`; `exp`. The credentials are then: access key id, the parent's access key id; secret access key, the SHA-256 in hexadecimal of the JWT; session token, the base64 of `jwt/` followed by the JWT. Read in the vendor's documentation on 2026-11-30 (same page as rule 12). Unverified: built on 2026-11-30 in `cocreiamo/build-cache`, and not yet observed accepted by the storage.

## Questions to answer before proposing

- Does the design need a bucket chosen at run time, which a binding cannot give?
- Is the cost computed from the figures of rule 2, read again on the day?
- Do the objects have an extension, or a cache rule, where they are meant to be cached?
- Does every lifecycle rule declare both transitions?
- Is the separation asked for by bucket, which a token gives, or by prefix, which only a temporary credential gives?
- Does the design rest on rule 13 before the storage has been seen to accept such a credential?
- Who holds the parent token, and can the writer do without it?

## Where the result goes

The bindings in the Worker's `wrangler.jsonc`; the bucket, its name and its lifecycle in a unit of `cocreiamo/infrastructure`. Decisions that rest on these rules: ADR 0001 of `cocreiamo/sites`, ADR 0015 of `cocreiamo/infrastructure`, ADR 0001 of `cocreiamo/build-cache`.

The token and its bucket in a unit of `cocreiamo/infrastructure`, asked for with an issue there (`agents/platform.md`); the signing of temporary credentials in the service that issues them, today `cocreiamo/build-cache` (its ADR 0001).
