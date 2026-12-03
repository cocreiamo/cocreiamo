# Contributing

Thank you for considering a contribution. This guide applies to every
repository of the organization that does not have its own; a repository with
its own guide says what is specific to it and points here for the rest.

## Before you start

- Read the
  [Code of Conduct](https://github.com/cocreiamo/.github/blob/main/CODE_OF_CONDUCT.md).
- Contributions are accepted only under the contributor license agreement of
  the organization. CLA Assistant asks you to sign it on your first pull
  request. The text is the `CLA.md` of the repository, where it has one.
- Report security problems privately, as described in the
  [Security Policy](https://github.com/cocreiamo/.github/blob/main/SECURITY.md),
  not in an issue or a pull request.

## Setting up

Clone the repository, then install [mise](https://mise.jdx.dev) and run:

```sh
mise trust && mise install
mise run check
```

`mise run check` runs everything CI runs, and `mise run format` formats your
changes. Run `mise run setup` once to install the shared hooks and their
adapters (`hooks/README.md`). If the repository defines `mise run hooks:install`, run it to check
your commits and pushes locally.

Container work uses podman, which needs no daemon and no root. Docker is not
used.

## Making a change

- Every change reaches the default branch through a pull request.
- The pull request title follows
  [Conventional Commits](https://www.conventionalcommits.org), for example
  `feat: accept tokens from a second issuer`. Releases and changelogs are
  generated from these titles.
- Every commit is signed.
- Every dependency is pinned to an exact version, and every GitHub Action to
  the full commit SHA of a release.
