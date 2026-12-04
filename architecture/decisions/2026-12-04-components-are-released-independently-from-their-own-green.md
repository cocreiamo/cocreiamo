---
id: "2026-12-04-components-are-released-independently-from-their-own-green"
date: "2026-12-04"
decided: "Each component of the monorepo is released on its own: only from a commit its own green ref (green/<folder>) has reached, which advances when the tests of the component and of its dependencies pass, as Bazel's graph declares them; versions are independent, one package per folder, tags <component>-vX.Y.Z (release-please in manifest mode); what is released is decided by the touched folders and the commit scopes; the release pull request is merged only by the founder; artefacts are published by digest, with provenance and a bill of materials. Interfaces between components get contract tests; rollback restores the previous digest and green never moves backwards; public mirrors start from green or release tags; commit scopes must name the touched components. Bazel covers every component from now on."
words: "preferisco la strada per componente facendo coprire bazel tutto FIN DA SUBITO adatti ciò che c'è allineandolo a questa decisione ... tutto ciò che diventi documentazione, requirements etc"
supersedes: none
authorises:
  - "settings:mise-tasks/components/promote"
scope: "the green refs green/<folder> of this repository"
class: "moving a green ref forward to a commit of main whose tests passed"
end: "until revoked"
alternatives:
  - "One main-green for the whole monorepo: simpler, but one fragile component stops every release."
applied_in:
  - "shared/skills/releasing-a-component/SKILL.md"
recorded_by: copilot
---

It refines the two speeds of main and main-green of 2026-12-03: main-green becomes one green ref per component.
