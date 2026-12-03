---
id: "2026-11-29-a-tool-may-write-into-the-working-tree"
date: "2026-11-29"
observed_by: platform
observed: "A third-party tool run in the working tree may download files into it; the tree is read before everything is added to a commit."
evidence:
  - "the push refused on 2026-11-28 for a 123 MB binary downloaded by the drafting tool"
proposed_home: "check: a size limit before a commit"
status: "captured"
---
