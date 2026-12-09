---
id: "2026-12-09-the-database-stays-disposable-with-pgbackrest-and-no-cnpg"
date: "2026-12-09"
decided: "A database on Hetzner stays disposable in a healthy form: a persistent disk, the PostgreSQL write-ahead log copied continuously and encrypted to R2 with pgBackRest (the fork in third_party/pgbackrest), and a weekly automatic restore drill that proves the machine can be thrown away and recreated. CloudNativePG is not used for now."
words: "«ok per [the paragraph on the persistent disk, the log copied to R2 and the weekly restore drill] ma no cnpg (bandito per ora, nel senso adotteremo una marea di estensioni non cnpg friendly) e non voglio combatterlo»"
supersedes: none
alternatives:
  - "CloudNativePG (CNPG) with its pgBackRest plugin: not chosen for now. The organization will adopt many PostgreSQL extensions that are not CNPG-friendly and does not want to fight the operator."
  - "A backup without a restore drill: not chosen, a backup that is never restored is not a guarantee."
authorises: []
scope: ""
class: ""
end: ""
applied_in:
  - "architecture/decisions/"
recorded_by: copilot
---

The words were said in Italian on 2026-12-09. The text in square brackets is the copilot's summary of the paragraph the founder approved, not the founder's own words.

It details the disposable database of [databases and appliances run on Hetzner Cloud in the EU](2026-12-09-databases-and-appliances-run-on-hetzner-cloud-in-the-eu.md).

## What it means

- The database sits on a persistent disk.
- The write-ahead log (the continuous record of every change) is copied continuously, encrypted, to R2 with pgBackRest, using the fork in `third_party/pgbackrest`.
- A restore drill runs automatically every week and proves the machine can be thrown away and recreated.
- CloudNativePG is not used for now. The fork `third_party/cnpg-plugin-pgbackrest` is therefore not used for now either; it stays where it is and nothing is deleted.

## Undo

A later decision of the founder supersedes this one; CloudNativePG can be reconsidered then.
