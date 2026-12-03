---
number: 15
title: A product's build cache is a public bucket, written with credentials that last minutes
status: accepted
accepted: 2026-12-03
date: 2026-11-30
decision-makers:
  - founder
---

# A product's build cache is a public bucket, written with credentials that last minutes

## Context and Problem Statement

A product builds with a tool that reuses what an earlier build produced, if
it can fetch it: a cache shared between the jobs of its pipeline, and a
mirror of the external files its build pins. The product asked the platform
for both (record `work/2026-11-30-a-build-cache-and-a-mirror-of-pinned-downloads-for-the.md`). Its jobs run on machines of the hosting platform,
outside every cloud of ours, and it estimates from 10 to 20 terabytes read
in a month if every job fetches what it needs.

Whoever can write the cache decides what every later build reuses. So the
question is two: where do the files live so that reading them costs
nothing we cannot bear, and how does a job write them so that no branch of
the product can?

## Decision Drivers

- No machine to keep running, except those declared in the architecture
  repository, and nothing to remember for years
  ([principles](../../skills/infrastructure-principles/SKILL.md), rule 10).
- No credential that outlives a run is stored where a branch can read it.
- What decides who may write is checked by the platform, not by a
  convention a workflow is trusted to follow.
- The product is open source: its cache may be read by anyone, a
  contributor's fork included.
- The cost follows what is stored, not what is read.

## Considered Options

- A public bucket of the edge platform, written with temporary credentials
  that a Worker gives to a job of the default branch
- A cache server with stored passwords, as the product first proposed
- A bucket of the cloud platform, used by the build tool directly with the
  job's federated identity
- A Worker that receives the files and stores them

## Decision Outcome

Chosen option: "A public bucket of the edge platform, written with
temporary credentials", because it is the only one with no machine, no
price for reading, and no credential in the product's repository.

The cache and the mirror are one bucket, served at a name of ours. Anyone
reads it there: the build tool of a job, of a fork, of a person. Reading
costs nothing by the gigabyte.

A job that may write asks a Worker of the platform, showing the token the
hosting platform gives every job. The Worker checks the signature of the
token and what it says: the repository by its identifier, the default
branch, an event that only a change of that branch or the schedule starts,
a workflow file listed in the Worker's own repository, a machine of the
hosting platform. Then it answers with credentials of the storage that
last minutes, read and write objects of that bucket and nothing else. The
job writes to the bucket directly; no file passes through the Worker.

To give those credentials the Worker holds one token of the storage, for
that bucket alone. The pipeline creates it and writes it where the Worker
reads it; no person sees it, and it is not in the product's repository.

What a key of the cache names is removed by age: seven days for the
records of what an action produced, fourteen for the files themselves,
never for the mirror, whose files a pin may refer to for years.

### Consequences

- Good: no machine, and no price that grows with reading.
- Good: a branch of the product cannot write the cache: it cannot obtain a
  token that says the default branch, and the list of the workflows that
  may write is in a repository it cannot change.
- Good: nothing is stored in the product's repository.
- Bad: one more Worker, about a hundred lines that are ours, and an error
  in the check of the token would let a stranger write. Its tests are the
  claims, one refusal each.
- Bad: one stored token, held by the Worker. It reaches one bucket.
- Bad: removal is by age, not by use: a file read every day is removed
  like one never read, and built again. The storage does not know when a
  file was last read.
- Bad: the build tool sends files uncompressed over this protocol, and
  cannot ask the bucket which files it still has; a record may outlive a
  file it names, and the tool then runs that action again.
- Neutral: whoever administers the storage can write the bucket. The
  design removes the path through a branch, not the administrator.

### Confirmation

- The bucket, its name, its rules of age and the token the Worker holds
  are a unit of this repository, with its tests.
- Each condition on the token is a test of the Worker: a token that fails
  one is refused.
- The product tries the first build: a write from the default branch, a
  read without credentials from the public name, and a job of a branch
  that is refused.

## Pros and Cons of the Options

### A public bucket, written with temporary credentials

- Good: no machine; reading is free; nothing stored in the product.
- Bad: a Worker and a stored token that are ours to keep.

### A cache server with stored passwords

- Good: removal by use, compression, and a check that a record's files
  exist.
- Bad: a machine to keep running and to pay, and two passwords stored
  where workflows read them.

### A bucket of the cloud platform, used directly

- Good: no code of ours and no stored credential: the job's federated
  identity writes.
- Bad: every gigabyte read leaves that cloud at a price. At the volume the
  product estimates, reading would cost more in a month than everything
  else the organization runs.

### A Worker that receives the files and stores them

- Good: one address to read and to write.
- Bad: it does not work. A request to a Worker has a size limit below the
  largest files the product writes, and the build tool follows no redirect
  to a place that would accept them (read by the product in the tool's
  source on 2026-11-30).

## More Information

The request and the facts the product read are in the record `work/2026-11-30-a-build-cache-and-a-mirror-of-pinned-downloads-for-the.md`. The decision
of the founder, on 2026-11-30: no server; the public bucket with a Worker;
seven and fourteen days.
