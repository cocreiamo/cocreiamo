---
name: infrastructure-principles
description: "Use when taking or proposing any design decision on the Cocreiamo infrastructure repository, reviewing a proposal or ADR, or choosing between tools or options: the criteria that decide, and the questions to answer before proposing."
---

# Infrastructure principles

The criteria behind every design decision in this repository. They are not
decisions themselves: a decision is an ADR, and each ADR says which of these
criteria settled it.

Cocreiamo is one person. Its infrastructure (Google Cloud, GitHub,
Cloudflare) is described as code in a public repository, and the founder
wants not to have to return to it for years.

## Use this when

- Taking or proposing any design decision.
- Reviewing a proposal, a pull request or an ADR.
- Choosing between options, including tools and scope.

## Rules

1. **Adopt before building.** A need is met first by a feature of a tool
   already adopted, then by a widely used tool, and only last by code of our
   own. Every proposal says which parts are adopted and which are ours, and
   the second list is kept short. Example: OpenTofu's own encryption of plan
   files instead of an action that encrypts them. What is ours today is
   listed in ADR 0007.
2. **Ordinary before niche.** Between two designs that work, the one most
   teams use is chosen, even when the other is more elegant. A project with
   few users, one maintainer or no stated support for our tools is not
   adopted for something the infrastructure depends on. Example: a bucket
   for the state. Not: state in a git branch (ADR 0004).
3. **Little upkeep for years.** A design that leaves something to remember
   (a key to keep offline, a credential that expires, a procedure done by
   hand) loses to one that does not. Upkeep that cannot be removed is turned
   into pull requests that are safe to approve (ADR 0010). Example: a key
   service that rotates keys. Not: a key held only in a GitHub secret with
   an offline copy (ADR 0005).
4. **Secure by design, in the open.** The repository is public and is
   designed as if every file, comment and log were read by an attacker. A
   choice that cannot be undone once something is public is made on the
   cautious side. Example: plan summaries in public, detail encrypted
   (ADR 0008).
5. **Production first.** There is one environment and it is production.
   Nothing is designed as a trial to be hardened later.
6. **Guardrails before code.** No OpenTofu code is written before the checks
   that guard it exist and run: the requirement, its verification, the task
   and the workflow come first.
7. **No extra party.** A service or application run by a third party is not
   given access to the organization when the same result is reached inside
   the platforms already used (GitHub, Google Cloud and Cloudflare), unless
   it is on the list of allowed providers kept in the architecture
   repository (`strategy/allowed-providers.md`, decision of 2026-12-03). Not:
   an orchestrator's cloud (ADR 0007). An application the organization
   already uses on all its repositories (Renovate, CLA Assistant) is used
   here too, so that the repositories work the same way (ADR 0001, 0010).
   Hostinger is admitted for now by the founder's decision of 2026-12-03, as
   a dispensation recorded in the architecture repository
   (`strategy/dispensations.md`), where its reason and its end are: it is not
   on the list, and it is left to expire.
8. **The founder decides.** A proposal carries one recommendation; nothing
   is written, committed or applied before the decision.
9. **Facts have a date and a source.** A tool is judged on what its own
   documentation says, read on a stated day. What comes from memory is said
   to come from memory, and what could not be verified becomes a work record.
10. **No machine to keep running, except those declared in architecture.**
    A design that needs a machine somebody must keep running loses to one that
    does not (ADR 0015, 0017). The machines the platform does keep, the lean
    server of the transition and later the cluster, are declared in the
    architecture repository, with the provider and the price the founder
    chose; nothing else is added without being declared there first
    (decision of 2026-12-03).

When two rules conflict, security (4) and little upkeep (3) come before
convenience, and "adopt" (1) does not justify adopting a new third party (7).

## Questions to answer before proposing

- Which adopted tool already does this? If none, which widely used one?
- What would be written by us, in how many lines, and who keeps it current?
- What must someone remember or keep for this to go on working in five
  years?
- What becomes public, and can it be taken back?
- Which requirement in the model does it satisfy, and how is it verified?
- Does it give anyone outside GitHub, Google Cloud and Cloudflare access to
  the organization, and is that party on the list of allowed providers?

## Where the result goes

A decision becomes an ADR in `docs/adr/`, with the alternatives rejected and
the rule that rejected them. What must hold becomes a requirement in
`requirements/` (one file per requirement). What is still to decide or to verify becomes an
work record in `work/`, never a section of an ADR.
