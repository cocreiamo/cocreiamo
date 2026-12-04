---
id: "2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo"
date: "2026-12-03"
decided: "The target is one public monorepo of the organization plus one parallel private monorepo; phases 3 and 4 close first, then the public monorepo is built without anima, and anima is imported only when the monorepo is mature and the founder says so, then published back as its own public repository with Copybara."
words: 'allora anima dentro monorepo + copybara. i privati si stanno in un monorepo parallelo privato. ha senso? ok per "Chiudiamo le fasi 3 e 4…" ma poi li uniremo. ok? prima avremo il monorepo, senza anima, e poi quando monorepo maturo importeremo anima lavorandoci solo dopo che te lo dico.'
supersedes: none
alternatives:
  - "Stay multi-repository: not chosen, because every change that crosses repositories needs several pull requests and a bump of the shared pin, and the configuration management and the traceability of ISO/IEC/IEEE 12207 would span many graphs instead of one."
  - "One monorepo with everything, public and private together: not chosen, because GitHub visibility is per repository, so private content would make the whole repository private, and a private repository has no native merge queue on the Team plan."
  - "Keep anima outside the monorepo forever: not chosen, because it leaves the product outside the single graph of configuration management and traceability; anima is imported later and published back as its own public repository with Copybara, so its public identity does not change."
  - "Name the public monorepo `platform`: not chosen, because it is already the name of a team."
  - "Name the public monorepo `organization`: not chosen, because it says less than the content."
applied_in:
  - "work/2026-12-03-migrate-to-the-public-monorepo.md"
  - "work/2026-12-03-create-the-private-monorepo.md"
  - "work/2026-12-03-epic-migration-to-the-operating-model.md"
recorded_by: copilot
---

## What is decided

- One public monorepo holds the public repositories of the organization: `.github`, `architecture`, `infrastructure`, `sites`, both websites, `status`, `publish` and `build-cache`.
- One parallel private monorepo holds the private repositories, the private client repositories among them.
- Order: phases 3 and 4 of [the epic](../../work/2026-12-03-epic-migration-to-the-operating-model.md) close first; then the public monorepo is built without anima; anima is imported only when the monorepo is mature and the founder says so, and Copybara publishes it back as its own public repository. The criteria of "mature" are the founder's to set and are not written yet.

## Releases and Copybara

The founder's words (2026-12-03, evening): «si ok.. credo che copybara lo useremo solo per anima, se per te va bene.»

- Every release is built from the monorepo; tags are prefixed by product, for example `anima/v1.2.0`, and the release goes through `publish`.
- Copybara is used only for anima, to publish it as its own public repository `cocreiamo/anima`. No other part of the monorepo is mirrored.

## Names

The founder approved the names («si ok», 2026-12-03, evening): the public monorepo is `cocreiamo/cocreiamo` and the private one is `cocreiamo/cocreiamo-private`.

## Consequences

- The `anima-*` forks of upstream components stay separate repositories, because they track their upstream.
- Public never depends on private; the private monorepo may depend on the public one, never the reverse.
- The private monorepo uses Trunk.io for its merge queue, as already decided in [`github-native-merge-queue-is-the-default`](2026-12-03-github-native-merge-queue-is-the-default.md); the public monorepo has the native queue.
- Configuration management and traceability of ISO/IEC/IEEE 12207 become simpler: one graph of requirements, decisions, work and verifications instead of one per repository.
- No release of anima changes: none until the founder says so.
