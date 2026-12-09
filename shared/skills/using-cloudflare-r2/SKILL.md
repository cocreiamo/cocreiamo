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

1. **A Worker reaches an R2 bucket only through a binding declared when it is deployed**; it cannot choose a bucket by name at run time, and the number of bindings a Worker takes is Unverified: the limits pages read on 2026-12-09 give none (the figure came from the limits page of D1). So one bucket per subtenant means a deploy to add a subtenant. Read in the vendor's documentation on 2026-11-30 and again on 2026-12-09 (https://developers.cloudflare.com/r2/api/workers/workers-api-reference/: an `r2_buckets` entry maps a variable to a bucket; nothing chooses one at run time).
2. **R2 does not charge for data read out.** Free each month: 10 GB stored, 1 million class A operations (writes) and 10 million class B operations (reads); beyond that, 0.0185 USD per GB-month (0.015 for subscriptions that started before 2027-01-01, until 2027-03-15), 4.50 USD per million class A and 0.36 USD per million class B. Read in the vendor's documentation on 2026-12-09 (https://developers.cloudflare.com/r2/pricing/); corrected from 0.015; read it again before relying on a figure.
3. **Egress decides where a store read by hosted runners lives**: a cloud bucket elsewhere charges for every gigabyte read out to the hosting platform's runners, and R2 does not (rule 2). This decided ADR 0015 of `infrastructure/`.
4. **A single PUT to R2 through the S3 interface takes up to about 5 GiB**. Read in the vendor's documentation on 2026-12-09 (https://developers.cloudflare.com/r2/platform/limits/: 5 GiB single part; multipart up to 4.995 TiB in at most 10,000 parts; one write a second to the same key).
5. **On a bucket's custom domain the path is the object key, and nothing else is offered**: a missing object answered 404, the root answered 404 and could not be listed, and an anonymous PUT was refused. Observed on 2026-11-30.
6. **A custom domain of a bucket answers 403 "error code: 1014" just after creation, while its certificate is pending**; minutes later it served; the documentation says the domain "takes a few minutes to change from Initializing to Active". Observed on 2026-11-30: wait before reading the 403 as a defect.
7. **The edge caches by file extension by default**, so an object with no extension is not cached unless a cache rule says so; a cached 404 lasts 3 minutes by default. Read in the vendor's documentation on 2026-12-09 (https://developers.cloudflare.com/cache/concepts/default-cache-behavior/: caching is by extension, a 404 is cached 3 minutes when the origin sends no cache header; the page does not name files without an extension, a cache rule covers them).
8. **In `cloudflare_r2_bucket_lifecycle`, every rule declares both `delete_objects_transition` and `abort_multipart_uploads_transition`.** The platform returns the rules sorted by their id and returns both transitions for every rule, so a rule that declares only one of them shows as a change at every plan; declaring both gave a clean plan. Observed on 2026-11-30 with the provider cloudflare/cloudflare 5.29.0. How to tell such a change from drift is `skills/using-opentofu-terragrunt/SKILL.md`, rule 7.
9. **`max_age` of a lifecycle transition is in seconds.** Observed on 2026-11-30 with the same provider. The documentation of lifecycle rules (https://developers.cloudflare.com/r2/buckets/object-lifecycles/) speaks of days (`Days`, `DaysAfterInitiation`; a default rule aborts multipart uploads after seven days) and does not mention seconds. Unverified: what the age of an object counts from.
10. **An R2 API token can be scoped to one bucket, not to a key prefix.** A long-lived credential therefore separates writers by bucket only. Read in the vendor's documentation on 2026-12-09 (https://developers.cloudflare.com/r2/api/tokens/: bucket scoping on Object Read and Object Read & Write; no prefix).
11. **For the S3 interface of R2, the access key id is the id of the token and the secret access key is the SHA-256 of the token's value.** Read in the vendor's documentation on 2026-12-09 (same page; for tokens made by the API); observed working on 2026-11-30, with a site published through the S3 interface.
12. **Temporary credentials of R2, derived from a parent token, can be limited to prefixes and to single actions.** They can be signed locally, with no call to the platform; the actions list works with local signing only, and exactly one of `scope` or `actions` is set. Read in the vendor's documentation on 2026-12-09 (https://developers.cloudflare.com/r2/api/s3/temporary-credentials/).
13. **A locally signed temporary credential of R2 is a JWT, HS256, signed with the parent's secret access key.** Its claims: `bucket`; `actions` or `scope`; `paths.prefixPaths` or `paths.objectPaths`; `sub`, the account id; `iss`, the parent's access key id; `aud`, `<account>.r2.cloudflarestorage.com`; `iat`; `exp`. The credentials are then: access key id, the parent's access key id; secret access key, the SHA-256 in hexadecimal of the JWT; session token, the base64 of `jwt/` followed by the JWT. Read in the vendor's documentation on 2026-12-09 (same page as rule 12), which gives the key derivation, HS256 and `paths.prefixPaths` or `paths.objectPaths`, but not the other claims: they are Unverified there. Unverified: built on 2026-11-30 in `services/build-cache/`, and not yet observed accepted by the storage.

## Questions to answer before proposing

- Does the design need a bucket chosen at run time, which a binding cannot give?
- Is the cost computed from the figures of rule 2, read again on the day?
- Do the objects have an extension, or a cache rule, where they are meant to be cached?
- Does every lifecycle rule declare both transitions?
- Is the separation asked for by bucket, which a token gives, or by prefix, which only a temporary credential gives?
- Does the design rest on rule 13 before the storage has been seen to accept such a credential?
- Who holds the parent token, and can the writer do without it?

## Where the result goes

The bindings in the Worker's `wrangler.jsonc`; the bucket, its name and its lifecycle in a unit of `infrastructure/`. Decisions that rest on these rules: ADR 0001 of `services/sites/`, ADR 0015 of `infrastructure/`, ADR 0001 of `services/build-cache/`.

The token and its bucket in a unit of `infrastructure/`, asked for with a work record for it (`agents/platform.md`); the signing of temporary credentials in the service that issues them, today `services/build-cache/` (its ADR 0001).

## Sources

- https://developers.cloudflare.com/r2/pricing/: free tier, storage and operation prices, egress free. Read 2026-12-09, R2 version none (hosted service).
- https://developers.cloudflare.com/r2/platform/limits/: object and upload sizes, bucket and rate limits. Read 2026-12-09, R2 version none (hosted service).
- https://developers.cloudflare.com/r2/api/tokens/: token scoping, permissions, the S3 key and secret of a token. Read 2026-12-09, R2 version none (hosted service).
- https://developers.cloudflare.com/r2/api/s3/temporary-credentials/: prefixes, actions, local signing and derivation. Read 2026-12-09, R2 version none (hosted service).
- https://developers.cloudflare.com/r2/api/workers/workers-api-reference/: bindings and conditional requests. Read 2026-12-09, R2 version none (hosted service).
- https://developers.cloudflare.com/r2/buckets/object-lifecycles/: lifecycle rules, days. Read 2026-12-09, provider cloudflare/cloudflare version 5.29.0 observed.
- https://developers.cloudflare.com/r2/buckets/public-buckets/: custom domains, no listing at the root, default caching. Read 2026-12-09, R2 version none (hosted service).
- https://developers.cloudflare.com/cache/concepts/default-cache-behavior/: cache by extension, 404 for 3 minutes. Read 2026-12-09, Cloudflare cache version none (hosted service).
