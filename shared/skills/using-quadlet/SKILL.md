---
name: using-quadlet
description: "Use when writing, validating or debugging Quadlet units and pods under systemd: readiness gating, the pod exit policy, start order, the journal of a failing pod, static validation of units, a readiness target that stays down, tmpfs options and start limits."
metadata:
  family: technology
  paths: "**/*.container, **/*.pod, **/*.image"
---

# Using Quadlet

How Quadlet units, pods and their systemd wiring behave. Observed on 2026-11-27 and 2026-11-28 in a product repository with the podman 6.2.0 and systemd 262.1 that a Fedora bootc base ships, not the podman of the host; other versions are unverified. Rootless podman itself is `using-podman`.

## Use this when

- Writing a `.container` or `.pod` unit, a health check or a readiness target.
- A pod fails and every unit in it reports a dependency failure.
- Checking units without starting them.

## Rules

1. **Express readiness by gating.** With `Notify=healthy` a container unit stays activating until it is healthy, and units ordered after it (`Requires=`, `After=`) stay inactive; a target that `BindsTo=` all of them and is `After=` them stays inactive until then, and a published port refuses connections until then. Keys used: `HealthStartupCmd`, `HealthStartupInterval`, `HealthStartupRetries`, `HealthCmd`, `HealthInterval`, `HealthRetries`, `HealthOnFailure=kill`, `Notify=healthy`; podman wires them as transient systemd timers, so with no systemd no check runs. Not: `podman kube play` ignores readiness probes and removes a volume claim when it tears down..
2. **Validate units statically inside a container of the image that holds the generator, with no network.** Set `QUADLET_UNIT_DIRS=<dir>`; run `/usr/lib/systemd/system-generators/podman-system-generator --dryrun`; run the generator into a directory (`... /tmp/gen /tmp/gen /tmp/gen`); then `systemd-analyze verify /tmp/gen/<unit>.service` on each unit. It catches an unknown key ("unsupported key"), "Failed to parse Restart=sometimes" and "Unit missing.service not found". Not: expecting a bad value to be caught; `HealthOnFailure=explode` passes both tools, and `systemd-analyze --generators=true verify` prints "No configuration found." and checks nothing..
3. **Read the pod service's journal first when a pod fails.** Not: expecting the container units to show the cause; the generated pod service has `Restart=on-failure` with the default start limit, reaches "start-limit-hit" within a second, and every container unit then fails with result 'dependency'..
4. **Bring the readiness target back with an upholding drop-in.** `BindsTo=` stops the target when a part leaves the active state, and nothing starts it again when the part is back. Example: a drop-in of `multi-user.target` with `Upholds=<readiness>.target`, and the parts with `StartLimitIntervalSec=0`. Not: a target that stays down after a restarted part..
5. **Order the starts of the containers of a pod, and let a run-to-completion unit retry.** Observed on 2026-11-27: concurrent `podman run` into one pod together with the cleanup of an exiting container hung the nested podman (a futex wait). List the other units in `After=`, and give a run-to-completion unit `Restart=on-failure`..
6. **A pod stops when a run-to-completion container ends first, unless its exit policy is set to continue.** `ExitPolicy=continue` in the `.pod` unit. Not: the default, which the generated pod uses (`--exit-policy stop`, the Quadlet default in the documentation): when such a container exits and no other container runs yet, the pod stops and every unit of it cascades down..
7. **Do not give `Tmpfs=` a user id.** Example: `Mount=type=tmpfs,destination=<dir>,tmpfs-mode=1777`. Not: `Tmpfs=<dir>:uid=1000`; the runtime rejects it ("unknown mount option uid")..
8. **A unit that must act over time stays up and is gated like any other; a failure of it is reported by the readiness check.** A long-running container with `Notify=healthy` that fails ends, and the target leaves the active state; a health command that prints the units that are not active and what each said gives the container engine that output as the answer. A unit is overridden with a drop-in `<unit>.container.d/*.conf` under `/etc/containers/systemd/`. Not: `StartLimitIntervalSec=` in `[Service]` (the unit stopped retrying after five starts). Not: the last lines of a unit's journal as the reason (systemd's own lines); read `journalctl --unit <unit> --identifier <container name>`. Observed on 2026-11-28..

## Questions to answer before proposing

- Does the readiness target come back after a part restarts?
- Does a run-to-completion container stop the pod?
- Were the units checked by the generator, and does anything depend on a value it cannot check?

## Where the result goes

Units to the repository's own directories. Related skills: `using-podman`, `using-bootc`.

## Sources

- https://docs.podman.io/en/latest/markdown/podman-systemd.unit.5.html: Notify=healthy, the Health keys, ExitPolicy of a pod unit (default stop), Tmpfs=, drop-ins, QUADLET_UNIT_DIRS and --dryrun; its last 5 KB (after character 100000) were not read, and it says nothing of start limits or of podman kube play. Read 2026-12-09, podman version none pinned here (documentation of the latest).
