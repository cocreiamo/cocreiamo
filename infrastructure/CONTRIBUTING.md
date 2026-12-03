# Contributing

This repository describes the infrastructure of one company. It is public so
that it can be read, reused and corrected; it is maintained by one person.
Corrections and suggestions are welcome as pull requests.

The organization's
[contributing guide](https://github.com/cocreiamo/.github/blob/main/CONTRIBUTING.md)
applies here: the code of conduct, the contributor license agreement, how
security problems are reported, the setup and the rules of a change. This
page holds only what is specific to this repository.

## What a pull request from a fork gets

A pull request from a fork receives no credential and no secret, so it gets no
plan ([ADR 0006](docs/adr/0006-pipeline-identity-and-access.md)). The
maintainer reads the change and, if it is to go on, brings it into a branch of
this repository.

## Setting up

The shared standards of the organization are a submodule, `shared/`: clone
with `--recurse-submodules`, or run `git submodule update --init` in a clone
made without it. The development container holds everything else. Then, as
in the organization's guide, with one command more:

```sh
mise trust && mise install
mise run hooks:install
mise run check
```

## Making a change

- Never write the detail of a plan or a value of a resource in public
  ([ADR 0008](docs/adr/0008-plan-visibility.md)).
- A change in what the pipeline or the repository must do starts in the
  requirements model (`requirements/`, one file each).
- A decision that shapes the design is recorded as an ADR in `docs/adr/`,
  with the alternatives that were rejected.
- A known gap or defect of an adopted component is a problem report in `work/` (its file name holds `gap-nnn`; a workaround names its code, GAP-nnn).

Where each kind of fact lives is the table of [AGENTS.md](AGENTS.md).
