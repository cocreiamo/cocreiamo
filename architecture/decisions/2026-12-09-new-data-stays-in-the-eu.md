---
id: "2026-12-09-new-data-stays-in-the-eu"
date: "2026-12-09"
decided: "New data stays in the European Union: R2 buckets and D1 databases are created with the EU jurisdiction."
words: "«si ok»"
supersedes: none
alternatives:
  - "Default (automatic) location: not chosen, it places data by the nearest point and gives no jurisdiction guarantee."
  - "Move the existing data too: not decided here; only new data is covered."
authorises: []
scope: ""
class: ""
end: ""
applied_in:
  - "infrastructure/"
recorded_by: copilot
---

The words were said in Italian on 2026-12-09.

Applies to the buckets and databases created from now on. It builds on [new buckets only on R2](2026-12-06-new-buckets-only-on-r2.md). Read on 2026-12-09: D1 supports the jurisdiction `eu`, set only at creation and never changed later (https://developers.cloudflare.com/d1/configuration/data-location/); for R2, once a bucket is created its jurisdiction cannot be changed (https://developers.cloudflare.com/r2/reference/data-location/). A resource created without it is therefore recreated. Logpush cannot write directly to a bucket with a jurisdiction; the same R2 page gives the workaround of an S3-compatible endpoint.

## Undo

A later decision of the founder supersedes this one; a resource already created in the EU jurisdiction cannot be moved out of it.
