---
id: "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"
date: "2026-12-04"
decided: "Recover from the old product repository what is not specific to the product (promotion to main-green, the scheduled whole-history secret scan, fork synchronisation, the generic CI tasks renamed to the task-naming skill, the register of workflow moments, release automation, the hermetic development container, the organization's legal texts, and the local agent dispatcher, to be reviewed). Consolidate the workflows (CodeQL runs on its own triggers; reuse.yml removed; the pull-request and due workflows each one file; one deploy workflow; plan and drift one file; the folder jobs become one Bazel job). Adopt the practices of mature monorepos as requirements: code scanning, scheduled secret scan, promotion by the full suite, provenance and bills of materials, vulnerability scanning, remote cache and affected targets, fork refresh, automated updates, link checking and restricted outbound traffic. Before each recovered piece is built, the copilot says whether it is the right way to do it."
words: "prendi tutto al volo ora. task ci devono però passare la nuova nostra skill. factory prendili ma rivedremo. codeql dovremo usarlo. si fai tutto. per non dimenticarci fai diventare tutto requirements ciò che può diventarlo e le quick wins falle al volo"
supersedes: none
applied_in:
  - ".github/workflows/codeql.yml"
  - ".github/workflows/pull-request.yml"
  - ".github/workflows/due.yml"
recorded_by: copilot
---

The founder also asked, for the mirror of base images and for every other recovered piece, whether it is the right way before it is built.
