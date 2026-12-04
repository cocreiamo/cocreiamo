---
number: 1
title: A job proves what it is with its token, and the Worker signs the credentials itself
status: superseded
date: 2026-11-30
decision-makers:
  - founder
links:
  - target: 2
    kind: supersededby
---

# A job proves what it is with its token, and the Worker signs the credentials itself

## Context and Problem Statement

The decision is taken in cocreiamo/infrastructure, ADR 0015 "A product's
build cache is a public bucket, written with credentials that last minutes":
anyone reads the bucket, and a job of a product's default branch asks a
Worker for temporary credentials to write it. This repository is that
Worker. Whoever writes the cache decides what every later build reuses.

Two things are local and are recorded here: which conditions the token of a
job must meet, and how the Worker obtains the credentials it answers with.

## Decision Drivers

- A branch of the product, a fork and a person who cannot change the default
  branch must not be able to write.
- What decides is a claim the hosting platform signs, never something the
  job says about itself.
- Adopt before building: nothing of ours in cryptography.
- The credentials allow what the build tool needs and nothing else.

## Considered Options

- Sign the credentials in the Worker, with the adopted library
- Ask the storage platform's interface for the credentials at every request

## Decision Outcome

Chosen option: "Sign the credentials in the Worker", because it is the only
way the storage offers to name the actions the credentials allow, and
without it they would also allow listing the bucket.

### The conditions on the token

The token is the one GitHub Actions gives a job (OpenID Connect). It is
verified with the library `jose`: signature against the keys GitHub
publishes, algorithm RS256 only, issuer, the audience of this service, an
expiry that is present and not passed. Then every one of these must hold,
and a claim that is absent fails its condition:

| Claim                                  | Must be                                         | Why                                                                                                  |
| -------------------------------------- | ----------------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| `repository_id`, `repository_owner_id` | those of an entry of `writers.json`             | An identifier is never given to another repository; a name can be, after a rename or a transfer.     |
| `repository`                           | the name of that entry                          | The entry is one repository, and the workflow files below are written with its name.                 |
| `event_name`                           | `push` or `schedule`                            | Only a change of the default branch or the schedule starts them.                                     |
| `ref`, `ref_type`                      | `refs/heads/main`, `branch`                     | The default branch, and not a tag of the same name.                                                  |
| `workflow_ref`                         | in the entry's `workflow_refs`                  | A workflow file listed here, as it is in the default branch.                                         |
| `job_workflow_ref`                     | equal to `workflow_ref`, or in the entry's list | The job is defined in that file, or in a reusable workflow listed here. No reusable workflow is yet. |
| `runner_environment`                   | `github-hosted`                                 | A machine of the hosting platform, which no one of the product administers.                          |

The events refused include those whose token says the default branch
although the run is not a change of it: `pull_request_target` and
`workflow_run` run for a proposed change, `workflow_dispatch` is started by
hand by anyone who may write to the repository, and `merge_group` runs for
a change not yet merged.

The list of writers is `writers.json` of this repository, built into the
Worker. A product cannot change it: adding a workflow file is a pull request
here.

### Credentials signed in the Worker

The storage documents two ways to obtain temporary credentials
([Temporary credentials](https://developers.cloudflare.com/r2/api/s3/temporary-credentials/),
read on 2026-11-30): asking its interface, or signing them locally with the
secret of a parent token. The page says that naming the permitted actions
"is currently supported via local signing only"; the interface offers
presets, and the narrowest preset that writes also lists the bucket.

So the Worker signs: a token of the kind the page describes, with `jose`,
carrying the bucket, seven actions (read and write one object, in one
request or in parts) and the three folders of the cache. Listing, deleting
and copying are not among them. The credentials last one hour: longer than
the build of a job, shorter than a day.

### Consequences

- Good: the credentials cannot list or delete, and reach three folders of
  one bucket.
- Good: no request to the storage platform's interface for each job, and no
  second token of that interface held by the Worker.
- Good: verification and signing are the adopted library's; ours are the
  comparison of the claims and the shape of the answer.
- Bad: the secret of the parent token is held by the Worker. Whoever reads
  it can sign credentials for that bucket until the parent token is
  revoked; revoking it ends every credential derived from it.
- Bad: credentials given cannot be withdrawn one by one before they expire.
- Bad: a product that renames a workflow file, or moves a job into a
  reusable workflow, is refused until the list here changes.
- Neutral: a refusal names the claim that failed, so a product can tell why
  without anyone reading a log, and an attacker learns only what the
  conditions in this record already say.

### Confirmation

- Each condition is a requirement of `model/build-cache.sysml` with a test
  of the same name: a token that fails it is refused.
- A test opens the credentials the Worker signs and compares every claim.
- Not confirmed here: that the storage accepts these credentials and
  refuses what they do not name. The first build of the product tries it
  (ADR 0015 of cocreiamo/infrastructure, Confirmation).

## Pros and Cons of the Options

### Sign the credentials in the Worker, with the adopted library

- Good, because the actions are named one by one.
- Good, because nothing is asked of another service to answer a job.
- Bad, because the format of the signed token is the storage's, and a
  change of it breaks the Worker.

### Ask the storage platform's interface for the credentials at every request

- Good, because the storage signs and the format is its concern.
- Bad, because the actions cannot be named: the preset that writes also
  lists.
- Bad, because the Worker would hold one more token, of the interface.

## More Information

The decision and the alternatives to the whole design are in ADR 0015 of
cocreiamo/infrastructure. What a job sends and receives is in the
[README](../../README.md).
