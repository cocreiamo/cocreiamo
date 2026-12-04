# Third-party code

Every folder here is a snapshot of a project that is not ours, the fork we kept of it, without its history. The folder is named after the upstream repository.

- One version of each library, in one place: a second copy of a library is not added.
- Never edited by hand. A change to a snapshot comes from upstream, through an import tool (Copybara, a later work item), or it is a patch recorded below.
- `METADATA.toml` in each folder says what the snapshot is: the upstream repository, the upstream commit it is based on, the ref and commit imported from our fork, the licence (SPDX identifier, read from the upstream licence file), how many commits we carry on top of upstream and their subjects. `mise run third_party:check` fails when a folder has none.
- The upstream licence files stay in the folder. The licence of the snapshot is the licence of its upstream, not the licence of the rest of the repository (`REUSE.toml` annotates each folder with its upstream licence and ignores the identifiers inside the files; a vendored dependency keeps its own licence file where it sits).
- The folder is outside the formatters, the spell checker, the secret scan and the vulnerability scan of this repository: third-party code is not ours to change, and its findings are upstream's to fix. The scans of what we build from it belong to the build.
- A change here touches no folder check of `ci.yml`, only the root checks.
