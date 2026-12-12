# Organization repository: instructions for AI agents

This repository holds the projects of one organization, one folder each, with its `catalog-info.yaml`. The standards, the reusable workflows and the infrastructure modules are those of `cocreiamo/cocreiamo`, called pinned by commit.

- Every change is a pull request; commits are signed; merge, never rebase, never force push.
- Never write a secret. A secret is a name an Environment holds, never a value in a file.
- A path of `CODEOWNERS` needs the founder's review; do not work around it.
- A zone and a bucket carry `prevent_destroy`: a plan that would destroy one fails, and stays failing.
