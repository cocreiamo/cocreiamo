---
id: "2026-12-09-databases-and-appliances-run-on-hetzner-cloud-in-the-eu"
date: "2026-12-09"
decided: "When the organization runs its own databases or appliances (a PostgreSQL fork, or Keycloak with PostgreSQL), they run on Hetzner Cloud in the EU, and Cloudflare Workers reach them through Hyperdrive. Cozystack follows on the same provider when scale justifies it. Nothing is spent now. A database is treated as disposable: the guarantee is the backup and its tested restore."
words: "«io sono d'accordo su partire da hetzner»"
supersedes: none
alternatives:
  - "Fly.io: not chosen. It is the cheapest (about 3.7 USD a month) but a US company, so the data would depend on a US provider (https://docs.fly.io/about/pricing)."
  - "Railway, Render and Northflank: not chosen. No EU region is stated, or they cost more."
  - "Cloudflare Containers: not chosen. The disk is ephemeral (a sleeping instance restarts from the image), snapshots exist only on explicit call and are limited to 20 GB, the product is still in beta, and the smallest instance always on costs about 9.5 USD a month including the 5 USD plan fee (https://developers.cloudflare.com/containers/platform/pricing/)."
authorises: []
scope: ""
class: ""
end: ""
applied_in:
  - "architecture/decisions/"
recorded_by: copilot
---

The words were said in Italian on 2026-12-09.

## What it means

- Where: a database or appliance that the organization runs itself (a PostgreSQL fork, or Keycloak with PostgreSQL) runs on Hetzner Cloud, in the EU. Hetzner is an EU company, so the data stays in the EU without a US provider.
- How Workers reach it: Cloudflare Workers connect through Hyperdrive (https://developers.cloudflare.com/hyperdrive/).
- Cozystack: it follows on the same provider when scale justifies it. The minimum is 3 nodes of 8 cores and 24 GB each (https://cozystack.io/docs/install/hardware-requirements/). There is no hosted Cozystack, only support by Aenix and Hidora (https://cozystack.io/support/).
- Cost now: nothing. Anima is frozen and the register runs on D1.
- Disposable: a database is treated as disposable. The guarantee is the backup and its tested restore, consistent with the recovery point and recovery time of 24 hours already decided (`2026-12-09-backup-recovery-point-and-time-are-24-hours`, in pull request #132 until merged).

It builds on [Cozystack is the target and comes later](2026-12-03-cozystack-is-the-target-and-comes-later.md), which left the provider to be chosen at purchase, and on `2026-12-09-new-data-stays-in-the-eu` (pull request #132 until merged), which keeps new data in the EU.

## Undo

Nothing is bought or built by this decision, so it costs nothing to reverse. A later decision of the founder supersedes it.
