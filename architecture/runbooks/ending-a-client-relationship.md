# Ending a client relationship: export, erasure and retention of the client's data

For a client whose site is hosted outside this monorepo, on a managed WordPress host. It serves the requirements `a-clients-data-can-leave-at-the-end`, `a-clients-data-is-erased-when-asked` and `a-clients-data-is-kept-for-a-declared-period` ([`model/stakeholder/`](../model/stakeholder/)), from the decision [`the-founder-answers-the-open-questions-of-the-12207-gaps`](../decisions/2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps.md). The compliance of each real site is read when its repository is touched.

The record of each real client, with its name and its dates, lives in the private monorepo under `freelance/<client>/`, never in this repository. This file is the generic procedure; the steps are carried out and written down there, in the record of the engagement (`strategy/life-cycle-records.md`, Supply).

## When

The relationship ends (the engagement is accepted and closed, or the client leaves), or the client asks for their data to be erased at any time.

## 1. Export

1. Take the full files of the site (themes, plugins, uploads and configuration) and a dump of the database from the host, or from the host's own backup if the host offers no shell.
2. Take the media and anything the site holds outside the web root (forms, mail settings, a list of installed plugins with versions).
3. Pack them into one archive for the client, compute its checksum (SHA-256), and hand both to the client by the channel the client chooses. A secret of the site (passwords, keys) is rotated by the client; it is never copied into the record.
4. Record in the private monorepo: the date, what was handed over (by kind, not by content), the checksum and how it was delivered.

## 2. Retention

The data of the client that the organization still holds (the archive, the copies in its backups, the credentials it used) is kept only for the retention period declared to the client.

The default is 90 days after the end of the engagement, unless the client agreed a different period ([decision](../decisions/2026-12-04-a-clients-data-is-kept-90-days-after-the-engagement-unless-agreed-otherwise.md)): long enough to answer a question about the delivery, and no longer. The period is written in the engagement record at its start.

## 3. Erasure

Done on the client's request, or when the retention period ends, whichever comes first.

1. At the host: delete the site, its database and its media, or end the plan; then confirm that the host no longer serves it.
2. In the organization's own backups and copies: delete the archive and any copy of the data, and remove the access credentials the organization held for the site.
3. Record in the private monorepo what was erased, where and when, and who confirmed it (a role, never a person's name). What stays: the engagement record itself, without the client's personal data, and the invoice data that the law obliges the organization to keep.
4. Tell the client that it is done.

## Checks

- The record of the engagement says the retention period from its start.
- After step 3 a request for the site at the host fails, and a search of the backups finds no copy.
