---
id: "2026-11-27-verify-what-renovate-detects-on-its-first-run"
scope: infrastructure
title: "Verify what Renovate detects on its first run"
type: work-item
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-27"
closed: "2026-11-28"
origin: GitHub issue cocreiamo/infrastructure#6
labels: []
satisfies: [updatesProposed]
---

# Verify what Renovate detects on its first run

## Issue body (2026-11-27, founder)

ADR-0010 now uses Renovate as the application hosted by its vendor, configured by `.github/renovate.json`. To verify on its first run: that it detects the versions in `mise.toml`, in the workflows and, later, in the OpenTofu and Terragrunt files, without custom rules. The application must be installed for this repository: on 2026-11-27 it was not among the applications installed on the organization.

## Comments

### 2026-11-27, founder

The Renovate application was installed on every repository of the organization on 2026-11-27. Its first run and what it detects are still to be read.

### 2026-11-28, founder

Renovate opened pull requests for the tool manager, the language runtime, the providers and the container image after it was set to open them on this repository (2026-11-28); the Dependency Dashboard issue lists what it detects.

Closed on 2026-11-28 (done).
