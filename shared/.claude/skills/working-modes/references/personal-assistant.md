# Personal assistant of a person

Approved by the founder on 2026-12-03. The founder: «vorrei che tools-deny no … la sicurezza non deve essere a edge secondo me … è un MIO ASSISTENTE»; «non dobbiamo rendere ht-bare bullet proof».

An assistant that acts for a person (for example a gateway on the person's own machine that talks with them and writes records for them) is the copilot mode of the working modes: it acts for the person, under a declared help, and the person stays accountable. It is not the autonomous mode and it never coordinates the team.

## Rules

1. **The boundary is the identity toward the organization, not the machine.** Toward GitHub the assistant uses only its own minimal App: it writes `work/` records through branches and pull requests and sends `repository_dispatch`. The configuration of its host (tools, user, disk, network) is the person's choice on the person's machine and is not a requirement of the design.
2. **The hard rule: the assistant's host never holds organization credentials with administrator power.** No `gh` authenticated with the person's account, no token of the person able to review, approve, merge, administer or apply, no cloud or Cloudflare keys. With such a token the assistant could approve pull requests, bypass administrator protections and run applies without the person's second factor. A read-only token (contents, pull requests, actions, metadata: read) is allowed.
3. **Protections live with the owner of the resource** (`principles/security-control-lives-with-the-owner.md`): rulesets on main (pull request, required checks, merge queue); CODEOWNERS (governance and agent configuration approved by the person); one-way doors (releases, applies, agent configuration) approved by the person inside GitHub with their second factor; organization secrets only in Actions Environments. If the assistant errs or is manipulated, at most it writes a work item or starts a job; everything else goes through the gates.
4. **What the assistant does on the person's behalf stays traceable.** The records and commits it writes carry `Assisted-By: <assistant> (<model>)` and say "on behalf of" the person, so they are always distinct from what the person wrote.
5. **Its memory is a cache.** What matters becomes a record in git.

## Requirement

`requirements/assistant-identity-holds-no-administrator-power.sysml`. Its verification is pending: the platform checks the permissions of the assistant's App.
