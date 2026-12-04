---
id: "2026-11-27-verify-which-cloudflare-provider-version-cf-terraforming"
scope: infrastructure
title: "Verify which Cloudflare provider version cf-terraforming generates for"
type: work-item
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-27"
closed: "2026-11-27"
origin: GitHub issue cocreiamo/infrastructure#5
labels: []
satisfies: none
satisfies-reason: "A spike whose answer is a record; it pins a version and builds no requirement."
---

# Verify which Cloudflare provider version cf-terraforming generates for

## Issue body (2026-11-27, founder)

The Cloudflare provider changed incompatibly between major versions 4 and 5. Verify which one the pinned cf-terraforming generates code for, and whether Google Cloud's bulk export to Terraform is worth using for the adoption.

## Comments

### 2026-11-27, founder

Read on 2026-11-27 in the README of cloudflare/cf-terraforming: it generates configuration for version 5 of the Cloudflare provider, and `--modern-import-block` writes `import` blocks instead of commands. Whether Google Cloud's bulk export is worth using is decided when Google Cloud is adopted.

Closed on 2026-11-27 (done).
