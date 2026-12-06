---
id: "2026-12-06-new-buckets-only-on-r2"
date: "2026-12-06"
decided: "Every new bucket is on Cloudflare R2. The two Google Cloud buckets stay: the state of the infrastructure (reached through workload identity federation, encrypted with a Cloud KMS key, versioned) and the audit archive (Cloud Logging writes its sinks only to Google Cloud). The nightly backup of the organization adopts python-github-backup and writes only the packing, the upload to R2 and the restore check. The factory is specified waterfall: its requirements and their edge cases are written on a branch of their own and nothing is built before the founder's yes."
words: "«ok per [questi due restano su Google, perché legati alle chiavi e all audit. Da adesso, ogni nuovo bucket va solo su R2]» «ok per [python-github-backup]» «agenti autonomi non li facciamo ancora ma facciamo scrivere in un branch worktree a sé tutti i requirements, voglio che facciamo waterfall model per ciò quindi partiamo da stesura requisiti, e chiusura edge cases nei requisiti stessi. l implementazione non la facciamo fino a mio si.»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Move the state to R2: not chosen, it would replace a keyless federated identity with long-lived R2 keys to save a few cents a year (the state is about 400 KB)."
  - "Forward the audit log to R2 through a bridge: not chosen, a component written by us where the platform already archives."
  - "Write the export of the organization by hand: not chosen, a maintained tool does it."
applied_in:
  - "architecture/learnings/2026-12-06-what-the-field-learned-running-coding-agents-in-ci.md"
recorded_by: copilot
---

## Decision

1. New buckets: R2 only. The two Google Cloud buckets stay, bound to keys, identity and audit.
2. The backup of the organization adopts python-github-backup.
3. The factory: requirements and edge cases first, on their own branch; no design or build until the founder says yes.
