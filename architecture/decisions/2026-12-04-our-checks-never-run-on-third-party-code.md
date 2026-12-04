---
id: "2026-12-04-our-checks-never-run-on-third-party-code"
date: "2026-12-04"
decided: "No check of ours runs on third_party/: formatting, spelling, secret scanning (ours and the platform's push protection), code scanning, dependency updates and the folder checks all leave it out. A fork is checked by its upstream; what we change in it is checked where it is used."
words: "noi non dovremmo far girare i nostri controlli sui fork."
supersedes: none
alternatives:
  - "Run our checks on the forks too: not chosen, a fork is checked by its upstream and our checks would fail on code we never change."
applied_in:
  - ".github/secret_scanning.yml"
  - ".github/renovate.json"
  - ".github/workflows/codeql.yml"
recorded_by: copilot
---

The founder said it when the platform's push protection refused the snapshot of a fork for the example credentials of its upstream.
