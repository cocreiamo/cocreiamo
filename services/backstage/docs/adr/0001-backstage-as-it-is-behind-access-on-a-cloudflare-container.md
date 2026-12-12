---
number: 1
title: Backstage as it is, behind Cloudflare Access, on a Cloudflare container
status: proposed
date: 2026-12-12
decision-makers:
  - founder
---

# Backstage as it is, behind Cloudflare Access, on a Cloudflare container

## Context and Problem Statement

The founder decided on 2026-12-12 («backstage voglio») to adopt Backstage as the portal of the organization: a
window on what git declares and a form that opens pull requests. Git stays the truth and only GitHub Actions
applies; if the portal is down nothing breaks. The founder agreed on the split of who does what where (the
organizations and their projects are declared in repositories, the portal reads them) and said a fork with our own
code may come later («poi faremo fork di backstage con codice nostro custom»).

## Decision Drivers

- Adopt before building: the standard application, official plugins only.
- The portal holds no right to merge, no administration right and no Cloudflare write token.
- Sign-in is the identity provider the organization already has (Google behind Cloudflare Access).
- Nothing to keep: the database is rebuilt from git at each start.

## Considered Options

- The standard Backstage application, with the plugins it needs, in one container behind a Worker
- A fork of Backstage with code of our own
- A portal written by us

## Decision Outcome

Chosen option: "The standard Backstage application", because it is the adopted tool and a fork has no reason yet.

- The application is the one `@backstage/create-app` writes, cut to the plugins of the first version: the catalog
  with GitHub discovery of `catalog-info.yaml` in the `org-*` repositories and the GitHub organization provider for
  users and teams, the scaffolder with the GitHub module (one template, which opens a pull request), the GitHub
  Actions plugin of the Backstage community, and the Cloudflare Access sign-in (`cfaccess`).
- The database is SQLite in memory: the catalog is rebuilt from git when the container wakes.
- A Worker fronts one container (Cloudflare Containers). It refuses a request without the Access token and starts
  the container; Backstage verifies the token again with the audience of the Access application.
- The credentials of the GitHub App of Backstage are secrets of the Worker, read by name. The App reads and opens
  pull requests; it cannot merge and is not an administrator.
- The slow wake-up of the container is to be tried («proveremo e vedremo risveglio»); the fallback is a small
  always-on server.

### Consequences

- Good: nothing of ours to maintain besides a Worker of thirty lines and one template.
- Bad: Containers are in beta and need the paid plan of Workers; a cold start of Backstage takes time.

## More Information

The image is built from `Dockerfile` by the deploy workflow; its base is pinned by digest and the platform stores the
built image under its own digest. Undo: a later decision of the founder supersedes this one.
