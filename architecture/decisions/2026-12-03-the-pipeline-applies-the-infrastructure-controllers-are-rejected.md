---
id: "2026-12-03-the-pipeline-applies-the-infrastructure-controllers-are-rejected"
date: "2026-12-03"
decided: "Contradiction C02 is resolved. The pipeline (GitHub Actions and Terragrunt) applies the infrastructure and probably stays so, also with Cozystack. The in-cluster controllers of the vision text (Flux, Tofu Controller) are a rejected alternative. They may come back when (1) more than one cluster must be kept aligned, (2) drift must be corrected within minutes rather than at the next pipeline run, or (3) a cluster cannot be reached by the pipeline."
words: "probabilmente resterà cosi, si documenta l'alternativa scartata e criteri per cui potrà rientrare; si"
supersedes: none
applied_in:
  - "strategy/gap-analysis.md"
recorded_by: copilot
---

The first words are the founder's decision; the second, «si», confirms the three criteria that the coordinator proposed.

Verified before writing: Cozystack uses Flux internally. Its documentation says that Flux is the execution engine that reconciles the HelmRelease objects the Cozystack operator creates, and that system packages are "managed by FluxCD" (<https://cozystack.io/docs/v1.6/development/>, read 2026-12-03). So Flux exists as a part of Cozystack, not as our tool: it manages what Cozystack installs inside the cluster, and the pipeline of this organization still applies the infrastructure around it (cloud, edge, GitHub).
