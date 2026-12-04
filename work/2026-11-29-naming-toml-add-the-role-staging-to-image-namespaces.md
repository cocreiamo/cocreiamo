---
id: "2026-11-29-naming-toml-add-the-role-staging-to-image-namespaces"
scope: shared
title: "naming.toml: add the role 'staging' to image namespaces"
type: change-request
state: done
closed: "2026-12-04"
owner: platform
author: coordinator-export (sonnet) from .github
created: "2026-11-29"
closed: null
origin: GitHub issue cocreiamo/.github#18
labels: []
---

# naming.toml: add the role 'staging' to image namespaces

## Issue body (2026-11-29, founder)

The class `image-name` gives a package namespace a role as a suffix of the repository's name (`<repository>-build/<image>`, `<repository>-mirror/<image>`), and the released form `<repository>`.

A third role is needed: **staging** — the namespace a product's promotion pushes its tested candidate to, from which a separate publication repository copies it, by digest, to the released package (the platform's design for a publication gate that a branch cannot edit; cocreiamo/infrastructure issue 77). Proposed form: `cocreiamo/<repository>-staging/<image>`, example `cocreiamo/anima-staging/engine`.

Also to state with it, as the register's examples for this class already imply: nothing is trusted on a tag in a staging namespace; an image there is named only by digest.

Requested by the product coordinator on 2026-11-29; the class is owned by the product that publishes.

## Comments

### 2026-11-29, founder

The founder chose the word on 2026-11-29: **candidates**, not staging, which names an environment. The namespace of the product's built images is `anima-candidates`; the repository that publishes and infrastructure's ADR 0013 follow.

- 2026-12-04T08:15Z done by copilot / parent-session (opus): the class image-name of shared/standards/naming.toml takes the role candidates, the word the founder chose on 2026-11-29, with the rule that an image there is named by digest
