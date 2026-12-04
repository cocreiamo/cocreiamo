---
id: "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"
date: "2026-12-04"
decided: "Every behaviour that the sweep of 2026-12-04 found untested gets its test. Home-grown shell gives way to maintained tools and conventions: the SysML pilot tasks become Bazel rules, the Python wrappers become Bazel targets, the folder fan-out of ci.yml becomes the affected targets of Bazel, the three copies of a service's generator become one, the pull requests opened through the API use a maintained action with an App token, and the scripts that set tokens and merge settings become OpenTofu resources. The dependency graph and vulnerability alerts of the monorepo are turned on."
words: "si lancia un sonnet che scriva i test per tutti i 91 punti. si tutto ... ok fai ... come credi. dependency graph secondo me si"
supersedes: none
alternatives:
  - "Keep the home-grown shell and test it: not chosen, a maintained tool removes the code instead of guarding it."
  - "Leave the dependency graph off: not chosen, the dependency review and the vulnerability alerts need it."
authorises: []
scope: ""
class: ""
applied_in:
  - "the repository setting vulnerability-alerts, read back enabled on 2026-12-04"
recorded_by: copilot
---

The copilot recommended the dependency graph too; the founder's «secondo me si» settled it.
