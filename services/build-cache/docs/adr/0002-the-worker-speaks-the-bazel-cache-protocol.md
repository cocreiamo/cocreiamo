---
number: 2
title: The Worker speaks the Bazel cache protocol and writes through its binding
status: accepted
date: 2026-12-04
decision-makers:
  - founder
links:
  - target: 1
    kind: supersedes
---

# The Worker speaks the Bazel cache protocol and writes through its binding

## Context and Problem Statement

The monorepo builds with Bazel, hermetically, and a hosted build reads and writes a remote cache of the organization (`buildsShareARemoteCacheAndRunOnlyAffectedTargets`). Bazel's HTTP cache does plain GET and PUT and cannot sign requests in the S3 style. ADR 0001 answered a job with temporary credentials signed in the Worker, a form the storage has not yet been seen to accept. The founder asked whether the design still holds now that there is one repository, and what convention over configuration, aligned with the standards, would do.

## Decision Drivers

- A secret of the repository is readable from any branch: in one monorepo, a pull request of any folder could poison the cache of every folder.
- Convention over configuration: the client of the cache is Bazel as it is, with no code of ours.
- Integrity of what is reused: an entry that does not match its content is never stored (SLSA Build L3; ISO/IEC 27001, access control and integrity).
- Nothing of ours in cryptography that has not been seen working.

## Considered Options

- A key of the bucket as a secret of the repository.
- Temporary credentials signed by the Worker, as ADR 0001 decided.
- The Worker speaks the Bazel HTTP cache protocol and writes through its bucket binding.

## Decision Outcome

Chosen: the Worker speaks the Bazel HTTP cache protocol (`/ac/<hash>`, `/cas/<hash>`) and writes through its binding to the bucket, so no credential of the bucket exists outside the Worker. Reads go straight to the bucket's public name. A write presents the token of the job, as the standard credential helper of Bazel passes it, and the Worker checks the claims of ADR 0001: only a push of the default branch or a promotion of a component writes; a pull request reads. On `/cas/` the Worker computes the SHA-256 of the body and refuses a write whose hash differs from its key.

This replaces the signing of temporary credentials of ADR 0001; its conditions on the token stay.

### Consequences

- Good: no secret of the cache in the repository; Bazel needs only `--remote_cache` and a credential helper; a poisoned entry of the content-addressed store is impossible.
- Bad: every write passes through the Worker, so its limits on request size and time bound the largest output Bazel can store.
- The action cache (`/ac/`) cannot be checked by hash: only the trusted writers above may write it.

## More Information

The founder's words, 2026-12-04: «si va bene confermo aggiorna». Work item `work/2026-12-04-serve-the-bazel-remote-cache-from-the-build-cache.md`.
