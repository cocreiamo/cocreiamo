---
name: using-testcontainers-podman
description: "Use when writing or debugging a system test that starts containers with Testcontainers for Python on rootless podman: the API service, DOCKER_HOST, the reaper image, the socket path limit, cleanup, and sharing one started container between tests."
metadata:
  family: technology
  paths: "tests/system/**"
---

# Using Testcontainers on rootless podman

How Testcontainers for Python behaves on rootless podman, which has no daemon. The language of new tests is TypeScript (`skills/closing-boundaries-by-design/SKILL.md`): the Testcontainers library for Node reads the same variables of the environment, which these rules name, but what was observed here is the Python library, and the Node one is unverified until a test of ours runs on it. Observed on 2026-11-27 with Testcontainers 4.15.0 and rootless podman 4.9.3 in a product repository; another runner than that machine is unverified. Where a repository runs which tests, and when, is `running-tests`.

## Use this when

- Writing or debugging a test that starts a container.
- A test leaves containers behind, or cannot reach the socket.
- Where tests that share a started container are designed: `running-tests`.

## Rules

1. **Start podman's own API service for the session, on a short absolute socket.** `podman system service` on a socket named by the run under `$XDG_RUNTIME_DIR`; the service exits after 5 seconds without a request unless given `--time 0` (documentation of the command). The test started a container, read from it, and nothing was left behind. Not: a long path; a Unix socket path is limited to 108 bytes and podman rejects a relative `unix://` URL..
2. **Point Testcontainers at it with `DOCKER_HOST=unix://<that socket>`, and wait for the socket (`[ -S "$SOCK" ]`) before starting the tests.** Not: expecting a daemon to exist; none does..
3. **Stop the service and delete the socket afterwards, in a trap.** Example: `trap 'kill $SVC; wait $SVC; rm -f "$SOCK"' EXIT`..
4. **With the reaper, run it privileged and give it the socket; without it, disable it.** Example: `TESTCONTAINERS_RYUK_PRIVILEGED=true` and `TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE=<that socket>`; or `TESTCONTAINERS_RYUK_DISABLED=true`. Not: expecting the reaper to reach the socket unprivileged; rootless podman needed it privileged because it mounts the socket..
5. **Pin the reaper image by digest or disable it.** Not: expecting the reaper image to be fixed; Testcontainers pulls it at a version it chooses..
6. **Write the test with the ordinary API.** Example: `DockerContainer(image).with_exposed_ports(...).waiting_for(HttpWaitStrategy(...))`; it needs no podman-specific code..
7. **One started container is shared by the tests that do not disturb it; a test that disturbs it takes one of its own.** A start to readiness and a removal cost seconds a test that needs neither should not pay (observed on 2026-11-28 on a hosted runner: 46 s and 12 s for a database-sized image). Classify a test by what it leaves behind: reads and leaves it as found, shares; writes state another test could observe, shares only with names of its own, a log read from where it stood when the test began, and cleanup, otherwise takes its own; kills, stops, restarts, holds a write, reconfigures or injects a failure, always takes its own. Not: a test that asserts on "the only message" or "the whole log" of a shared container; it depends on the order of the others. A guard that snapshots the shared container before and after each test that used it (id, start, readiness, start of every running inner container) fails the test that disturbed it, not the next one.
8. Unverified: behaviour on a CI runner other than the machine of the spike; containers that need more privileges than the spike's (an image run as a container may need both `--cap-add SYS_ADMIN` and `--cap-add SYS_PTRACE`, see `using-bootc`); what the reaper cleans up after a test that fails midway (the spike's test passed)..

## Questions to answer before proposing

- Does the session start and stop its own API service, and clean its socket?
- Is the reaper pinned by digest or disabled?

## Where the result goes

Tests to `tests/system/`, the fixtures in its `conftest.py`. Related skills: `using-podman`, `using-bootc`, `running-tests`.

## Sources

- https://golang.testcontainers.org/system_requirements/using_podman/: the Go module's use of Podman, DOCKER_HOST, the socket and Ryuk privileged; it names neither TESTCONTAINERS_RYUK_DISABLED nor podman system service. Read 2026-12-09, testcontainers version none pinned here (documentation of the latest).
- https://java.testcontainers.org/features/configuration/: Ryuk disabling, the socket override and the Ryuk image property (the Java library, as the Python page is thin). Read 2026-12-09, testcontainers version none pinned here (documentation of the latest).
- https://testcontainers-python.readthedocs.io/en/latest/: the environment variables TESTCONTAINERS_RYUK_DISABLED, TESTCONTAINERS_RYUK_PRIVILEGED, TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE and RYUK_CONTAINER_IMAGE; it does not describe DockerContainer, HttpWaitStrategy or Podman. Read 2026-12-09, testcontainers-python version 4.15.0.
- https://docs.podman.io/en/latest/markdown/podman-system-service.1.html: the unix:// endpoint form, absolute examples only, and the 5-second inactivity timeout (--time). Read 2026-12-09, podman version none pinned here (documentation of the latest).
