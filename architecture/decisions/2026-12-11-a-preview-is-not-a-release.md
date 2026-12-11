---
id: "2026-12-11-a-preview-is-not-a-release"
date: "2026-12-11"
decided: "The preview of a site built for a pull request is not a release: it carries no provenance attestation and no bill of materials, because it is built from code not yet approved. Only a publication from main is a release, and every release is attested. The check of the supply chain tells the two apart by the publishing step itself: the action of the sites publishes a preview when it is given a prefix (pr-<number>/), and the live site when it is not."
words: "«fai come raccomandi»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Attest the preview as well: not chosen, an attestation states that an artefact came from the approved build of the repository, and a preview comes from a pull request nobody has approved yet; attesting it would sign what the review has not seen."
  - "Exempt the preview workflow by its file name: not chosen, a file renamed or a second preview workflow would slip past or be refused for the wrong reason; the prefix of the publishing step is what makes a publication a preview."
  - "Drop the check for every site: not chosen, the live site would lose the guarantee the requirement gives an adopter."
applied_in:
  - "shared/tools/src/lib/supply-chain.ts: a job that publishes only previews is not a release, and is refused if it may write attestations or its chain attests"
  - "shared/tools/tests/tree/workflows.test.ts: the preview passes; a preview that attests is refused; a release that does not attest is still refused"
  - "shared/requirements/a-preview-is-never-attested.sysml"
  - "shared/requirements/released-artefacts-carry-provenance-and-bill-of-materials.sysml"
recorded_by: copilot
---

The words were said in Italian on 2026-12-11, in answer to the copilot's recommendation: the check that every released artefact carries provenance and a bill of materials refused the workflow that publishes the preview of a pull request, which has neither. The founder approved the recommendation as stated above.

## Decision

1. **A preview is not a release.** It is built from a pull request, from code not yet approved, and served under `pr-<number>.` of the preview host only; it carries no attestation.
2. **A release is always attested.** A publication from main (an image, a Worker, the live site) carries a signed provenance attestation and a bill of materials, as before.
3. **The publishing step tells them apart.** The action of the sites publishes a preview when it is given a non-empty `prefix`; a job whose every publishing step is such is a preview.

## Consequences

A preview job that gains `attestations: write` or an attestation step is refused by the same check, so a preview cannot be mistaken for a release by someone who verifies it.

## Undo

A later decision supersedes this one; the check goes back to counting every publication of a site as a release.
