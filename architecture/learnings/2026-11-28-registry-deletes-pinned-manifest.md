---
id: "2026-11-28-registry-deletes-pinned-manifest"
date: "2026-11-28"
observed_by: author
observed: "A registry may delete a pinned image manifest within a day of the next rebuild (quay.io, the base of the engine image)."
evidence:
  - "anima gaps.toml GAP-060, observed 2026-11-28: the digest pin on main answered manifest unknown."
proposed_home: "gap: anima GAP-060"
status: "promoted to anima:gaps.toml#GAP-060 at 3a7152e"
---
