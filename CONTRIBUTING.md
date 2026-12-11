# Contributing

Thank you for considering a contribution. This guide applies to the whole
monorepo; a folder with its own guide says what is specific to it and points
here for the rest.

## Before you start

- Read the
  [Code of Conduct](CODE_OF_CONDUCT.md).
- Contributions are accepted only under the contributor license agreement of
  the organization. CLA Assistant asks you to sign it on your first pull
  request. The text is the `CLA.md` of the repository, where it has one.
- Report security problems privately, as described in the
  [Security Policy](SECURITY.md),
  not in an issue or a pull request.

## Setting up

Clone the repository, then install [mise](https://mise.jdx.dev) and run:

```sh
mise trust && mise install
mise run check
```

`mise run check` runs everything CI runs, and `mise run format` formats your
changes. Run `mise run setup` once to install the shared hooks and their
adapters (`hooks/README.md`); it installs the git hooks of `lefthook.yml`, which check your commits and
pushes locally.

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

## Tests

The test policy of the repository. Each point names what proves it.

- Logic is TypeScript in strict mode, configuration and wiring are CUE, and YAML and HCL hold no logic; the checks of the typed code run with `mise run typed:check` and its tests with `mise run typed:test` (`MIGRATION.md`).
- A change that changes behaviour comes with a test that fails without it. A fix comes with the test that would have caught the defect; the reviewer reads this, and no check proves it.
- A check of the repository is a requirement of the folder's model, with a test named like its verification, seen failing by the mutation score of its package (`mise run //shared:mutation:check-core`, `mutation:check-tools`); a `_detects_violation` companion that feeds it a wrong input only where mutation does not reach (`shared/requirements/requirements-model.md`, rules 5 to 7; checked by `mise run //shared:check`).
- Every test file is run by a target of its package (`shared/tests/test_test_coverage.py`).
- Coverage of statements is measured for the Workers and the Python tools and may not fall below the floor held by the requirement `statementCoverageHasAFloor` (`shared/requirements/statement-coverage-has-a-floor.sysml`); a floor is raised when a measurement is higher, and never lowered to pass.
- The parsers and the token logic of the Workers also have property tests (fast-check) in `services/*/tests/*-properties.test.js`.
- `mise run check` runs what CI runs; a test that passes only on a second run has failed (`shared/skills/running-tests/SKILL.md`, rule 14).
