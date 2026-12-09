---
name: using-adrs
description: "Use when writing, converting, checking or indexing decision records with MADR files and the adrs tool: required front matter, what adrs doctor does and does not check, the generated index, configuration that must not leak in from the user."
metadata:
  family: technology
  paths: "docs/adr/**, adrs.toml"
---

# Using adrs and MADR

How the `adrs` tool treats MADR records when run. How to write a record is the repository's own skill; the shared template is `references/templates/adr-madr.md`. Observed on 2026-11-27 and 2026-11-28 with adrs 0.13.0 in a product repository, and compared with the documentation on 2026-12-09 (sources below); a rule the documentation does not state is observed, and says so.

## Use this when

- Writing a new record in `docs/adr/` or converting an old one.
- A check passes or fails and you do not know why.
- Changing the generated index of the records or its generator.
- `adrs` lists nothing, or lists differently on another machine.

## Rules

1. **Create a record with `adrs new "Title"` and quote a multi-word title.**.
2. **Give every record `number` and `title` besides plain MADR front matter.** Example: `number: 4`, `title: ...`, `status: proposed`, `date: 2026-11-27`, `category: architecture`, `decision-makers: [founder]`. Not: plain MADR front matter; without `number` the record is not listed and no error is shown. Run `adrs export json` and count the records after converting. The documentation of the formats lists as front matter of MADR only `status`, `date`, `decision-makers`, `consulted` and `informed`, and puts the title in the H1 of the body: that `number` and `title` are needed in front matter is observed, not documented.
3. **Write decision makers as a YAML list, even for one.** Not: a bare string, which is not read..
4. **Check with `adrs doctor --warnings-as-errors`, and add what it does not check.** It checks required sections, status values, dates, numbering and Markdown links between records. Not: expecting it to check plain-text references to other records or the "Considered Options" section; a test of the repository must check what matters. The documentation read does not say what `doctor` checks, so this list is observed, not documented.
5. **Keep every key in `adrs.toml` and point the tool at it with `ADRS_CONFIG` in `mise.toml`.** Keys: `adr_dir`, `mode = "nextgen"`, `default_status`, `no_edit = true`, `[templates]` with `format = "madr"`, `variant = "full"` and `custom` for a shared template, and `[doctor]` with `warnings_as_errors = true`. Not: expecting the same result on every machine; the tool also reads a user-level configuration, so a key set in `adrs.toml` wins over a global one only if named there. The documentation gives the order of lookup: flags, environment variables (`ADRS_CONFIG` names a file), the project file (searched in the directory and its parents up to the git root), the global `~/.config/adrs/config.toml`, defaults; `adrs.toml` keys read there are `adr_dir`, `mode` (`compatible` by default, `nextgen`), `default_status`, `no_edit`, `[doctor]` with `ignore` and `warnings_as_errors`, `[templates]` with `format`, `variant` and `custom`. Unverified: that the tool has no way to inherit a configuration, which was read in its source. and a configuration read from another directory takes that directory as its root, so the configuration stays whole in the repository and only the template is shared. The template writes `number` and `title` but not `category` or `decision-makers`: add both by hand after `adrs new`. Read in the source of the pinned tool and tried in a scratch directory on 2026-11-28..
6. **Produce the index with a status column from the JSON export.** Example: `adrs export json | jq -r '.adrs | sort_by(.number)[] | ...'`. Not: the tool's own table of contents, which has no status..
7. **Detect a stale index by generating it again and comparing.** Not: expecting a mode that fails on a stale index; there is none..
8. **Pin the tool exactly and keep records in plain MADR.** Not: expecting a stable tool; it is a 0.x project..
9. Unverified: other `adrs` modes than `nextgen` with the `madr` template in its `full` variant, the other template formats the spike tried, and the tool's behaviour on records with a status other than the ones in use..
10. **`adrs link <new> Supersedes <old>` writes the link that the doctor of `adrs` asks for when a new record replaces an older one.** It rewrites the front matter of the record, so format the file afterwards. Observed on 2026-11-29 or 2026-11-30 (the day was not recorded), in a repository of the organization.

## Questions to answer before proposing

- Does the record list only options that were really considered?
- Are references to other records Markdown links?
- After the change, does `adrs export json` count every record?
- Does the decision belong in a new record or an amendment?

## Where the result goes

The record is a file in `docs/adr/` made with `adrs new`; the index is generated by the repository's generator. The tool comes from `mise.toml` (`skills/using-mise/SKILL.md`). Related skills: `using-mise`.

## Sources

- https://joshrotenberg.com/adrs/configuration.html: keys of `adrs.toml`, `ADRS_CONFIG`, the order of lookup, modes. Read 2026-12-09, adrs version 0.13.0 pinned (0.13.1 released 2026-12-04).
- https://joshrotenberg.com/adrs/formats.html: MADR 4.0.0 front matter fields; the title is in the body. Read 2026-12-09, adrs version 0.13.0 pinned (0.13.1 released 2026-12-04).
- https://raw.githubusercontent.com/joshrotenberg/adrs/main/README.md: the commands (`new`, `doctor`, `export json`, `link`, `config`) and the `--ng` flag. Read 2026-12-09, adrs version 0.13.0 pinned (0.13.1 released 2026-12-04).
- https://api.github.com/repos/joshrotenberg/adrs/releases/latest: the latest release and its day. Read 2026-12-09, adrs version 0.13.1 latest, 0.13.0 pinned.
