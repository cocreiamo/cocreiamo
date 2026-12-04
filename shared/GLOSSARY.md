# Glossary

Draft of 2026-12-03, written with the founder; terms are added and changed only with their agreement. One term, one meaning: when a word is ambiguous, the entry says which meaning applies here.

## Words with two meanings

- **Instance**: two meanings, always qualified. An **agent instance** is a running session of an agent (the default meaning in this repository). An **Anima instance** is one running installation of the Anima engine (see Organization, brands and the platform below).
- **Adapter**: two meanings, always qualified. A **tool adapter** lets a tool read a neutral source (see below). A **port adapter** is the product that provides a capability behind a port of the product (hexagonal architecture).
- **Platform**: the **platform** is the horizontal product the brands run on (Anima and what surrounds it); it is never the cloud, GitHub or DNS as code, which are the **control plane**. The **platform team** is a different thing: the team (an agent) that owns the control plane and this repository. Write "platform team" for the team and "platform" alone only for the product.
- **Agent / subagent**: a subagent is only an instance started by another instance; it is not a different kind of agent.
- **Issue**: no longer used; it was the word of the GitHub tool, whose issues are not used. Work is a typed record in `work/` (work item, change request, problem report, decision request or discussion).

## Organization, brands and the platform

Decisions: [`control-plane-platform-tenant-subtenant-organization`](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-12-03-control-plane-platform-tenant-subtenant-organization.md), [`tenancy-form-organization-tenants-and-tenant-zero`](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-12-03-tenancy-form-organization-tenants-and-tenant-zero.md), [`a-brand-is-a-tenant-and-its-customers-are-subtenants`](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-12-03-a-brand-is-a-tenant-and-its-customers-are-subtenants.md), [`anima-is-widened-to-the-engine-of-the-verticals`](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-12-03-anima-is-widened-to-the-engine-of-the-verticals.md) and [`ports-for-us-catalogue-for-tenants-and-the-meaning-of-an-app`](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-12-03-ports-for-us-catalogue-for-tenants-and-the-meaning-of-an-app.md).

- **Organization**: only Cocreiamo, the company, and its GitHub organization `cocreiamo`. It owns the control plane and the platform and is the customer of no one. A brand is never an Organization.
- **Shared repository**: `cocreiamo/.github`, the part of the architecture that every agent reads and the shared mechanism; every other repository includes it as the submodule `shared/`.
- **Control plane**: today's infrastructure of the company itself: Google Cloud, GitHub and Cloudflare, kept as code in `cocreiamo/infrastructure` and applied by its pipeline.
- **Platform**: the horizontal product the brands run on: Anima and what surrounds it. See also the platform team, in Words with two meanings.
- **Tenant**: a brand: a vertical business line of Cocreiamo that runs on the platform (`rogita`, the real-estate vertical; `freelance`, the founder's freelance work). The platform knows that a tenant exists and which Anima instances it has (zero, one or N). Declared in git; a brand name is public.
- **Tenant zero**: the tenant `cocreiamo`: Cocreiamo as a brand, holding its own things (website, status pages, later its own Anima instances); the first customer of the platform.
- **Subtenant**: a customer of a brand. The platform knows nothing about subtenants: how a brand isolates them (a database per customer, a schema, a column, a project per customer) is the brand's choice, an adapter of the brand. A subtenant is never public, for any brand: a codename only, the real name encrypted.
- **Anima**: the brand and the widened engine every vertical is launched on and standardised by. Each tenant runs zero, one or N Anima instances.
- **Anima instance**: one run of the Anima image with its data (decision 73 of 2026-12-04, founder «tutta la proposta ok»); a tenant has zero, one or N instances, and an instance has exactly one PostgreSQL server. "Instance" without a qualifier means an agent instance (see above); only Anima has instances in this sense.
- **PostgreSQL server**: the database server inside an Anima instance; never "PostgreSQL instance" and never "cluster". Exactly one per instance.
- **Database**: a database in the PostgreSQL server; a server has N databases.
- **Context**: a schema in a database, a bounded context; a database has N contexts.
- **Aggregate** (provisional): a table; to be designed with the requirements.
- **Entity** (provisional): a table prefixed by its aggregate; to be designed with the requirements.
- **App**: what the user uses: an Angular application for one audience, composing N contexts. It is not a database (the earlier entry "one database inside an Anima instance" is replaced).
- **API gateway**: the single entry of an Anima instance; it routes each call to the API of a context and applies identity and limits (decision 74 of 2026-12-04, founder «Tieni conto che il system of record è API first»). The system of record is API first: every context is exposed and used only through its API; an App calls contexts, across databases, through the gateway and never reads a database directly.
- **Composition layer** (optional): a layer of an App that joins the data of several contexts, only where needed; an App may call several contexts through the gateway without one.
- **Product**: what the organization builds and ships, one repository each (`anima`, `rogita`); a product has its features, epics and roadmap in its own repository.
- **Adopter**: who runs an installation of a product of the organization outside it.
- **Actor** and **factory agent**: two planes, two names. An **actor** is something that acts inside a vertical (a user, a service, a process of an App). A **factory agent** is an agent of the organization that builds and runs the verticals (author, reviewer). "Agent" alone, in this repository, means the factory agent.

## People and agents

- **Founder**: the human who leads the organization as architect. Always the one accountable; decides one-way doors.
- **Team**: a unit of the organization in the sense of Team Topologies (stream-aligned, platform, enabling, complicated-subsystem). The organization has three: product, platform (which also does the enabling) and the founder. A team has a charter, owns things, and keeps its memory in its repositories. Here a team is one **agent**: saying "the platform team" means the platform agent, never one of its instances.
- **Agent**: the professional identity of a team, treated as one person: its background (the agent definition, a system prompt), the skills it may use, what it owns and may change. An agent is not a running program.
- **Instance**: one running session of an agent: a brain and a body of that one person. Many instances of the same agent may run at once and must coordinate. An instance keeps nothing when it ends.
- **Role**: the way an instance works on one piece of work, the same for every agent: authoring and reviewing; there are two roles. Exploring (a spike) and trying the product as an adopter would are not roles but fields of a work item (`outcome: record`, `target`). The method of each role is uniform across teams.
- **Agent in the loop**: the loop of work belongs to the organization and its agents, not to a human who checks each step; deliberate friction (review, checks) keeps work legible. Never "human in the loop".
- **Reviewer**: the instance that judges a finished change. It must not be the agent that wrote it.
- **Enabling**: an activity of the platform team, not a team: it keeps standards, skills, agent definitions, the generator and the learnings cycle, so that the other teams acquire a capability without the platform doing their work. Its product, the common working method, is loaded by every agent.
- **Responsible / Accountable**: as in RACI. An instance can be responsible for a piece of work; only a human is accountable.

## Knowledge

- **Skill**: a written method for one kind of work, loaded when the work touches the paths it names. Technology skills are available to every agent; other skills belong to an agent's background.
- **Core**: the part of the method that every agent loads, whatever its team.
- **Memory**: knowledge that outlives an instance. It is kept as records in git, by kind (`memory/`): organizational, team, work in progress, episodic. An instance has no memory of its own.
- **Record**: one file, in markdown with front matter, that holds one fact of a given type with its state and links. The record in git is the source of truth; any tool that shows it (an issue tracker, a mailbox) is an adapter.
- **Adapter**: a thin piece that lets a tool read or show a neutral source (GitHub, Claude Code, Beads). It can be replaced without changing the source.
- **Context engineering**: choosing what enters an instance's context, and when: what is loaded at start, what is retrieved by following links, what is left out.

## Work

- **Work item**: one unit of work to do, with an owner and an acceptance (ISO 21502 work package; a task of the backlog). A GitHub issue is one way to show it.
- **Change request**: a request to change something already agreed or built (configuration management, ISO/IEC/IEEE 12207).
- **Problem report**: a defect or anomaly found in what exists, with its cause to be found (12207 problem resolution; IEEE 1044).
- **Incident**: something that went wrong while running; its cause becomes a problem (ISO/IEC 20000).
- **Decision request**: a question that needs a decision of the founder, with one recommendation.
- **Claim**: taking a work record by pushing its branch `work/<record file stem>`; a rejected push means it is taken. The branch stays as visible proof.
- **AI assistant**: an agent acting for a developer, on the developer's machine and under the developer's identity, in worktrees; the developer coordinates (`skills/working-modes/SKILL.md`). It is the main term; **copilot** is a synonym. The modes are **assistant** (the AI assistant drives, locally) and **autonomous** (an agent drives in GitHub Actions).
- **Driver**: whoever starts, watches and integrates the lots of a wave: the AI assistant, delegating to subagents for the founder, or the deterministic workflow in GitHub Actions. There is no coordinator agent; coordination is product management itself, the founder with the AI assistant (`skills/running-a-lot/SKILL.md`).
- **Autonomous agent**: an agent that runs in GitHub Actions under its own App identity (author or reviewer); a deterministic workflow, not an agent identity, coordinates in the developer's place.
- **Message**: one communication between instances, teams or the founder. A decision taken in a message is written as a record, or it is not taken.
- **Discussion**: a slow conversation between teams and the founder on something that is not yet a work item.
- **Brief**: what an instance receives to do one work item: goal, paths, acceptance, what not to do.
- **Handover**: what an instance leaves when it stops, so that another can continue.
- **Task record**: a short record written at the end of a work item: goal, outcome, time, rework, review findings, denials, surprises, what would have avoided the error.
- **Learning**: something found while working, recorded at once; it becomes a rule of a skill and then a check.
- **Postmortem**: the record of something that went wrong, closed only by a protection that exists.
- **One-way door**: a decision that is hard to undo; it is the founder's. A two-way door is decided by whoever does the work, and reported.
- **Backlog**: the set of work items not yet done, as records in git.
- **Milestone**: a named group of work items that together reach one state of the product.
- **Wave** (or **lot**): a batch of work items written together and verified together, so that the expensive verification runs once.
- **Spike**: an exploration that answers one question that can change one open decision; it stops when the decision is taken.
- **Session**: the run of one instance from start to end. **Context** is what that instance has in view at a given moment.
- **Worktree**: a separate working copy of a git repository where one instance works without touching the others' files.
- **Evidence**: what shows a claim is true: what was run, what was read. A rule nobody has seen working is marked `Unverified:`.

## Architecture and requirements

- **Requirement**: a statement of what must hold, in SysML v2, never naming a product. Organization-wide requirements live in `requirements/`; a repository's requirements refine and satisfy them.
- **Verification**: how a requirement is shown to hold: a test, and a companion test that shows the check detects a violation.
- **Decision record (ADR)**: a decision about architecture, with the options rejected and why.
- **Principle**: a criterion that decides between options.
- **Standard**: a technology, format or convention adopted by the organization (TOGAF Standards Information Base).
- **Architecture repository**: in the TOGAF sense, the two repositories `cocreiamo/.github` (what every agent reads, with the shared mechanism) and `cocreiamo/architecture` (what is read to decide and to remember), divided by use.
- **Capability**: something the platform or a product can do for its users (access, secrets, mail, backup), named after what it does, never after the product that provides it.
- **Port**: the contract of a capability, so that the product providing it can be replaced.
- **Component**: a product adopted from others and shipped inside ours, often as a fork kept in `third_party/`.
- **Gap**: a known defect or missing feature of something adopted.
- **Check**: an automatic verification that can stop a change. Every check is a requirement with its test.
- **Gate**: a check a change must pass to move forward (to merge, to promote, to release).
- **Threshold**: a limit written in the model, which a check compares against.
- **Generated file**: written by a tool from its source, never by hand.
- **Hook**: a program a tool runs before or after an action, to refuse or allow it.

## Delivery

- **Candidate**: an image built once from a verified commit, waiting to be promoted.
- **Promotion**: moving a verified candidate forward (the green ref of a component, the candidate package) without rebuilding it. Automatic.
- **Release**: publishing a version to adopters. Only from the merge of an approved release pull request.
- **Merge queue**: the line where a change is verified against the latest main before it merges. GitHub's native merge queue is the default; Trunk.io serves private repositories, where GitHub's queue is not available on the Team plan (decision [`github-native-merge-queue-is-the-default`](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-12-03-github-native-merge-queue-is-the-default.md)).
- **Main / green ref**: `main` is the trunk; `green/<component path>` is the last commit of main that passed the tests of that component and of those it depends on, and was promoted (one green ref per component, decision `components-are-released-independently-from-their-own-green`; `main-green` was the single ref of the earlier decision). Two speeds: fast checks guard the way to `main`; the full suite runs once, at promotion to the green refs (decision [`main-and-main-green-at-two-speeds-autonomy-in-every-capability`](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-12-03-main-and-main-green-at-two-speeds-autonomy-in-every-capability.md)).
- **Verdict**: the result of a review bound to a commit (`judge/verdict`): pass, or the list of defects.
- **Version**: a number in Semantic Versioning; only `0.0.*` until the founder says otherwise.
- **Licence of Anima**: AGPL-3.0-only or Elastic-2.0 at the recipient's choice; the enterprise part in `ee/` under a commercial licence. Contributions only under the contributor agreement (CLA); a plugin may carry any licence (plugin exception).
