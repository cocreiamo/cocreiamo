---
id: "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"
date: "2026-12-04"
decided: "Recover from the old product repository what is not specific to the product (promotion to main-green, the scheduled whole-history secret scan, fork synchronisation, the generic CI tasks renamed to the task-naming skill, the register of workflow moments, release automation, the hermetic development container, the organization's legal texts, and the local agent dispatcher, to be reviewed). Consolidate the workflows (CodeQL runs on its own triggers; reuse.yml removed; the pull-request and due workflows each one file; one deploy workflow; plan and drift one file; the folder jobs become one Bazel job). Adopt the practices of mature monorepos as requirements: code scanning, scheduled secret scan, promotion by the full suite, provenance and bills of materials, vulnerability scanning, remote cache and affected targets, fork refresh, automated updates, link checking and restricted outbound traffic. Before each recovered piece is built, the copilot says whether it is the right way to do it."
words: "prendi tutto al volo ora. task ci devono però passare la nuova nostra skill. factory prendili ma rivedremo. codeql dovremo usarlo. si fai tutto. per non dimenticarci fai diventare tutto requirements ciò che può diventarlo e le quick wins falle al volo"
supersedes: none
alternatives:
  - "Port the pieces of the old product repository as they were: not chosen, Bazel and the platform now do most of their work."
  - "Keep the practices of mature monorepos only in chat: not chosen, the founder asked that they become requirements so that they are not forgotten."
applied_in:
  - ".github/workflows/codeql.yml"
  - ".github/workflows/pull-request.yml"
  - ".github/workflows/due.yml"
recorded_by: copilot
---

The founder also asked, for the mirror of base images and for every other recovered piece, whether it is the right way before it is built.

## The right way of each recovered piece, confirmed by the founder

The founder's words: «si fai il modo giusto … fin da subito. fai tutto in un solo giro».

| Piece                        | How it is done here                                                                                                                         |
| ---------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| Mirror of base images        | Not built. Base images are pinned by digest in the Bazel graph and their updates are proposed automatically.                                |
| Promotion to main-green      | One green ref per component (`promote.yml`, `components:promote`).                                                                          |
| Whole-history secret scan    | The platform's native scanning of the public repository; its alerts become work records. gitleaks stays at the commit moment.               |
| Fork synchronisation         | Copybara, the tool already chosen for the public mirrors, also imports from upstream.                                                       |
| CI tasks of the old product  | Not ported: concurrency of the platform, the Bazel sandbox, the remote cache, Bazel test sizes and the `required` aggregator do their work. |
| Register of workflow moments | No register kept by hand: a test derives the moment from the triggers (`workflowsCancelOnlySupersededCheckRuns`).                           |
| Release automation           | The release tool in manifest mode, one package per component.                                                                               |
| Development container        | An image pinned by digest with only the task runner; Bazel brings the rest.                                                                 |
| Legal texts                  | `CLA.md`, `TRADEMARKS.md` and `PRIVACY.md` at the root; the agreement is signed through a workflow.                                         |
| Agent dispatcher             | Copied as it was, to be reviewed with the founder.                                                                                          |

Something that nothing uses is a step someone should take: the budgets of `www/lighthouserc.json` now run in the workflow of a site.
