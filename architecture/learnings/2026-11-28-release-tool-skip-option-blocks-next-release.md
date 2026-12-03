---
id: "2026-11-28-release-tool-skip-option-blocks-next-release"
date: "2026-11-28"
observed_by: copilot
observed: "A release tool run with the option that skips creating the release left the merged release pull request labelled as pending, then silently refused to prepare the next release while its workflow run stayed green; the label it expects did not exist in the repository. Class: adopting a tool with an option that removes a step the tool itself relies on, and a preparation that cannot proceed must fail loudly."
evidence:
  - "Observed in the product repository on 2026-11-28: the tool's message that untagged, merged release pull requests were outstanding, with a green run; a fix is being written there."
proposed_home: "skill: the release skill of the product, and check: a preparation that cannot proceed fails"
status: captured
---
