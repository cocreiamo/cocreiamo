---
id: "2026-11-29-publication-to-the-products-container-packages-only-from"
scope: infrastructure
title: "Publication to the product's container packages only from its default branch"
type: change-request
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-29"
closed: "2026-11-30"
origin: GitHub issue cocreiamo/infrastructure#77
labels: ["awaits-founder"]
---

# Publication to the product's container packages only from its default branch

## Issue body (2026-11-29, founder)

## The finding

Reported by the product on 2026-11-29, from an independent review of one of its lots. A workflow started by hand or by a push runs the workflow file of its own ref, so a condition written in a workflow cannot restrict who publishes: any ref of the product's repository can give its job the right to write packages with the repository's ordinary workflow token, the release package included. It happened once without malice (a manual run on a work branch published build images). Who can do it is who can push a ref to that repository; a pull request from a fork gets a token that only reads.

The same holds for the key of the App that promotes: it is a secret of the organization that every ref of the product can read, so any ref can ask for that App's token.

## The outcome

Publication to the product's container packages, and the App that promotes, can be used only from the default branch, by a gate that a branch cannot edit.

## Proposed design

1. A deployment environment in the product's repository, restricted to the default branch, declared as code where the identity that plans can read it and by hand otherwise.
2. The key of the App that promotes moves from the organization's secrets into that environment. Only the promotion's jobs name the environment.
3. The repository's workflows lose the right to write the packages: each package's access for the repository's workflows is set to read. This is a setting of each package with no documented interface: declared in `configured-by-hand.yaml`.
4. The credential that writes the packages lives in the same environment. First choice: the token of the App that promotes, given the permission to write packages. The platform's documents name only a classic personal token for the registry outside the workflow token and say nothing of an App's token, so this is **to verify by one trial** on a throwaway package before anything is built on it. If the trial fails: a classic personal token limited to writing packages, kept in the environment; one more long-lived credential, recorded as an accepted risk.
5. The mirror of base images uses the same gate.

## Order

Trial of point 4, then points 1 and 2 (they close the App's key on their own), then 3 and 4 together with the product's change to its promotion workflow, so that publication never stops working in between. Before the product's next release.

## Not decided here

Deleting the packages published from work branches: the founder's decision, asked by the product.

## Comments

### 2026-11-29, founder

## Result of the trial, 2026-11-29

Recorded in `docs/learnings/2026-11-29-an-app-token-cannot-write-an-organization-package.md` (#79).

- **Holds**: what a workflow token may do to a package is the role the package gives its repository for workflows. With that role at read, a job that gives itself the right to write packages is refused, with or without inheritance. Point 3 of the design works.
- **Does not hold**: the token of the App that promotes signs in to the registry and is refused the push in the three settings tried. Point 4 cannot use the App. The permission given to it for the trial is removed.
- **Done**: the environment `promote` exists on the product's repository, entered only from the default branch (#78). Points 1 and 2 stand as designed: the App's key moves into it.

## What is left to choose for point 4

A. **A classic personal token** limited to writing packages, a secret of the environment. Simple, known to work. It is a long-lived credential of a person, valid for every package that person can write, and it does not expire unless made to.

B. **A second repository that publishes**, with no stored credential. The product keeps the right to write only a staging package; a repository that holds nothing but the publication workflow has the role to write the release packages, and copies there, by digest, the image the promotion tested. The promotion starts it with the App's token, from the environment. That repository takes no branch but its default one (a rule refuses creating any other), so the workflow that runs is always the one on its default branch. More to build: a repository, a workflow, a rule, a staging package.

Recommended: B. It keeps the property the rest of this repository has (no long-lived credential that can change something), and a release becomes the copy of what was tested, never a second build. The founder decides.

### 2026-11-29, founder

State on 2026-11-29: the repository that publishes exists, with one branch and a protected default branch (pull request 80, ADR 0013). Left: the rehearsal of the copy on throwaway packages, the change of the product's promotion, then the released package read-only for the product's workflows and the App's key inside the Environment `promote`.

### 2026-11-29, founder

Done on 2026-11-29: the App that promotes is installed on the repository that publishes; that repository writes the released package; the App's key is a secret of the Environment that promotes, handed over by the pipeline (pull request 84, requirement R41). Left, when the product's promotion on its default branch uses the Environment and one promotion has passed: the product's role on the released package to read, and the organization secret deleted.

### 2026-11-30, founder

Closed by the platform's agent (Claude) on 2026-11-30, after reading on the platform: the release 0.0.2 of the product has the same digest in the name of candidates and under the released tag, copied by a run of the repository that publishes started by its dispatch event. Then: the product's role on the released package set to reading (read back on the package's page), and the secret of the organization that held the key of the promotion App deleted (the list of the organization's secrets no longer names it; the Environment that promotes still does).

Closed on 2026-11-30 (done).
