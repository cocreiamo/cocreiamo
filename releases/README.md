# Publish

The one place from which a container image of the organization is released.

A workflow run on any branch runs that branch's own file, so a repository
that builds cannot also be trusted to decide what is released. Here nothing
is built: a request names an image by digest and the tag it is released
under, and the workflow copies exactly that image. The repositories that
build may write only their packages of candidates; only this repository may write
the release packages.

## What holds

- The image is named by digest, and the digest is the content: whoever can
  write a package of candidates cannot change what is released.
- What may be released where is declared in `routes`: a namespace of candidates
  and the one package it is released under. Any other pair is refused.
- A tag that exists is never moved. Absent: the image is copied. Present and
  equal: nothing is done. Present and different, or unreadable: refused.
- The workflow starts only by a request made with a credential that the
  requesting repository keeps in an environment only its default branch
  enters. It cannot be started by hand or by a push.
- This repository has one branch. A rule of the organization refuses
  creating any other, so the workflow that runs is always the one here. A
  change arrives as a pull request from a fork.

## Asking for a publication

A `repository_dispatch` event of type `copy`, with the payload:

```json
{
  "source": "ghcr.io/cocreiamo/<namespace of candidates>/<image>@sha256:<digest>",
  "target": "ghcr.io/cocreiamo/<release package>:<tag>"
}
```

The run calls `mise run releases:copy -- <source> <target>` (typed code in `tools/`, tested with a stand-in registry). Then read the tag back from the registry: the request only starts the run.

The rules of this repository and the role it has on each package are kept in
[infrastructure/](../infrastructure).

## Licence

Apache-2.0, see [LICENSE](../LICENSE).
