---
id: "2026-12-03-reproducible-builds-for-the-build-cache"
scope: infrastructure
title: "Reproducible builds for the build cache: same input, same output, a shareable result"
type: work-item
state: dropped
owner: platform
author: platform / session (opus)
created: "2026-12-03"
closed: null
origin: founder's «si» of 2026-12-03 (backlog, not to be built now)
labels: []
satisfies: none
satisfies-reason: "Backlog not yet planned; no requirement exists for it yet."
---

# Reproducible builds for the build cache: same input, same output, a shareable result

Backlog. A build of the product that the build cache serves (ADR 0015) should be reproducible: the same input gives the same output, so a result built once can be shared and trusted by every other build. This is the principle of NixOS and Hydra; adopting Nix is not implied.

## What is wanted

- A statement of what makes a build of the product differ between runs (time, paths, order, network), and a way to measure it.
- The cache keyed by the input of a build, so that an equal input finds an equal result.
- Adopt before building: weigh what exists, Nix among the options and not as a premise.

## Log

- 2026-12-03, platform / session (opus): created on the founder's «si». Backlog; nothing is built.
- 2026-12-04T12:00Z dropped by copilot / parent-session (opus): Hermetic, checksummed, sandboxed builds are the Bazel decision
- 2026-12-04T06:30Z dropped by copilot / parent-session (opus) in the backlog triage: hermetic, checksummed, sandboxed builds are the Bazel decision
