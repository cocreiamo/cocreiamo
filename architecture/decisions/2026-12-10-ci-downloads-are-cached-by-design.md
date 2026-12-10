---
id: "2026-12-10-ci-downloads-are-cached-by-design"
date: "2026-12-10"
decided: "Every job of CI that runs a tool with a known download restores it from a cache keyed by the lock file or the pinned version that names it, declared once in CUE so that every job gets it, and a contract test fails on a job without it. What still asks the REST API of GitHub passes the job's token. A pull request whose base is not the default branch runs only the checks of the folders it touches; the full CI runs for pull requests into the default branch, in the merge queue and on a push."
words: "«si ok … fai i cambi si»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Wait for the hourly allowance to reset and push less often: not chosen, the stacked pull requests of the reorganisation push often by design, and a limit reached by ordinary work fails every workflow of the repository at once."
  - "A mirror of the downloads kept by the organization (a bucket or a registry): not chosen, the cache of the runner and the tools' own caches already hold them, keyed by what names them, at no cost."
  - "Run the full CI on every pull request and only cache: not chosen, the founder asked that a stacked pull request runs the checks of what it touches; the merge queue runs everything before a change reaches the default branch."
applied_in:
  - ".github/pipeline/downloads.cue: the downloads, their caches and which jobs a stacked pull request runs"
  - ".github/pipeline/checks.cue, security.cue, platform.cue: the workflows that use them"
  - "shared/requirements/every-job-that-installs-a-tool-restores-the-cache-of-its-downloads.sysml"
  - "shared/requirements/a-pull-request-stacked-on-another-branch-runs-only-the-checks-of-what-it-touches.sysml"
recorded_by: copilot
---

The words were said in Italian on 2026-12-10, in answer to the account of the day's failures: every job of CI failed with "API rate limit exceeded for installation", because eleven stacked pull requests pushed often and every run fetched the same things from GitHub again (`tflint --init` asks the API for its rulesets, the scanners upload to code scanning, the review of dependencies and the labels ask the API too). The founder approved the copilot's proposal as stated above.

## Decision

1. **Every download of a CI job is kept in a cache, keyed by what names it.** The downloads are declared once, in `.github/pipeline/downloads.cue`; the reusable check workflow restores all of them, and any other job that installs a tool restores those of its tools. Only a run of the default branch saves (`theCacheOfDownloadedToolsIsSavedOnlyFromTheDefaultBranch`).
2. **What still asks the REST API of GitHub passes the job's token**, never the anonymous allowance of a shared address.
3. **A stacked pull request runs only the checks of the folders it touches.** The scanners that report to code scanning, the review of dependencies, the title and the labels run for pull requests into the default branch; the checks that span the folders are skipped in `ci.yml`. The merge queue and the push run everything.

## Consequences

A pull request stacked on another branch is reviewed on fewer checks until it is retargeted to the default branch; the merge queue is where everything runs before the merge. The caches take room in the repository's allowance of the runner's cache, which evicts the oldest first.

## Undo

A later decision supersedes this one; the caches are removed from `downloads.cue` and the stacked jobs from `stacked`, with their requirements.
