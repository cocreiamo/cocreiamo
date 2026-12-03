---
name: using-podman
description: "Use when building, running, saving or waiting on containers with rootless podman, or asking a registry whether an image exists: the build format, health state, stop time, socket paths, what save and load keep and the registry's answers."
metadata:
  family: technology
  paths: "**/Containerfile"
---

# Using podman

How rootless, daemonless podman behaves when run. Docker is not used. Observed in a product repository with podman 4.9.3 on the host on 2026-11-27 and 2026-11-28, and on the hosted `ubuntu-24.04` runner for the registry findings. Units are `using-quadlet`, a bootc base is `using-bootc`, Testcontainers is `using-testcontainers-podman`.

## Use this when

- Building an image or running a container, rootless.
- Waiting for a container to be healthy or stopped.
- Saving and loading images, or caching them between runs.
- Asking a registry whether a tag or a digest exists.

## Rules

1. **Build rootless in the Docker image format.** `podman build --format docker -t <name> -f <Containerfile> <dir>`. Not: the OCI format, which prints "HEALTHCHECK is not supported for OCI image format and will be ignored". Observed on 2026-11-27 with podman 4.9.3 on the host..
2. **Wait for health by reading the health state.** Poll `podman inspect --format '{{.State.Health.Status}}'`. Not: `podman wait --condition=healthy`; with podman 4.9.3 on the host (2026-11-27) it returned at once with -1..
3. **Observe the state after a command that waits on the container runtime; do not trust its exit code, and read a build's verdict from what it keeps.** Observed on 2026-11-28 under heavy load: `podman kill` answered 125 ("timed out waiting for file .../exits/<id>") and removing a container 500 ("given PID did not die within timeout"); whether it stopped is a separate fact, read with `podman inspect --format '{{json .State}}'`. Stopped is Status `exited` only: after the 125, podman reports `stopped` with ExitCode -1 while the previous run is not finished, a `podman start` answers 0, and the previous run's late exit removes the new run; wait for `exited` (`podman wait --condition exited`) before starting again. A fully cached build prints nothing of a step, and a pipe to `tee | tail` in a `RUN` hides the exit status. Not: asserting the exit code of `kill`, `stop` or `start`..
4. **Allow time for a stop.** Observed on 2026-11-27: `podman stop -t 60` of a container holding a database took 41 s with a clean database shutdown. Not: a short stop timeout..
5. **Do not set a hostname in the host's UTS namespace and do not use a relative or long socket path.** A Unix socket path is limited to 108 bytes and podman rejects a relative socket URL. A hostname cannot be set in the host's namespace..
6. **Ask a registry with the tool that reads digests, and tell "absent" from "cannot tell".** Observed on 2026-11-28 with podman 4.9.3, also on the `ubuntu-24.04` runner image: `podman manifest inspect docker://<ref>` always fails (125, `unsupported transport "docker" for looking up local images`), and the bare reference answers unknown for an image of one manifest that is not in the Docker format (`Treating single images as manifest lists is not implemented`). Ask with skopeo: `manifest unknown` (or `name unknown`) is absent, a 403 on the token or `no such host` is unknown. Not: failure is absent..
7. **The digest of a manifest is not the identifier of an image: `podman save` and `podman load` keep the identifier, not the digest.** A release that must be the image that was tested is bound by the identifier..
8. **Do not cache the runtime's storage directory; save images with `podman save --multi-image-archive` and cache the archive, and remove an archive in the way first.** The caching of the storage directory does not work, and the tool refuses to write over an existing archive. Observed on 2026-11-28 on a plain `ubuntu-24.04` runner: a cold job took 23 to 40 minutes and 9.5 minutes with six inner images restored from such an archive..
9. **`podman manifest inspect` refuses a single-image manifest: read a pin from the registry over HTTP.** Unverified: observed 2026-11-28 only (learning `2026-11-28-manifest-inspect-refuses-single-image`).

## Questions to answer before proposing

- Is the build rootless, and does the image keep its health check?
- Does anything wait on the exit code of a command that can time out?
- Is "cannot tell" kept apart from "absent" wherever a registry is asked?
- Is an image bound to a test by its identifier, not its manifest digest?

## Where the result goes

Images to the repository's own directories; the pin of every image is the repository's. Related skills: `using-quadlet`, `using-bootc`, `using-testcontainers-podman`, `using-mise`.
