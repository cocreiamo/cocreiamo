---
name: using-bootc
description: "Use when building an image on a bootc base, shipping inner images in it, or running such an image as a container: the OCI directory of inner images, the image name, the digests, the capabilities a nested podman needs and the units that fail in a container."
metadata:
  family: technology
  paths: "**/Containerfile"
---

# Using a bootc base image

How an image on a bootc base, with inner images and nested podman, behaves. Observed on 2026-11-27 in a product repository with rootless podman 4.9.3 on the host and a Fedora bootc base shipping podman 6.2.0 and systemd 262.1. Podman itself is `using-podman`; units are `using-quadlet`.

## Use this when

- Building an image on a bootc base, or running `bootc container lint`.
- Putting images inside an image so that it starts with no network.
- Running such an image as a container.
- A container run of it reports failed units.

## Rules

1. **`bootc container lint` as a `RUN` passes inside a rootless build in the Docker image format.**.
2. **Ship inner images as an OCI directory copied by digest.** Example: in a build stage `skopeo copy --preserve-digests docker://...@sha256:... oci:/out/images:<full final name>`, then `COPY --from=... /out/images <dir>`; at first start a Quadlet image unit imports it offline with `Image=oci:<dir>:<full final name>`. The images are on disk twice afterwards. Not: baking an image store into a rootless build; overlay whiteouts are character devices ("cannot create special file ... Operation not permitted"), and `--cap-add SYS_ADMIN` and `--isolation chroot` did not help..
3. **Give the OCI reference the full final name.** Not: relying on `ImageTag=`; with an `oci:` source it is ignored and the name comes from the OCI reference, so the dependent unit tries to pull from `https://localhost/` and fails..
4. **Keep both digests in the lock.** Not: assuming the pinned digest is what is stored; the import records the per-architecture digest, not the index digest..
5. **Run the image as a container with two added capabilities, a volume for the inner storage and the published ports on the loopback.** Example: `podman run -d --cap-add SYS_ADMIN --cap-add SYS_PTRACE -v <volume>:/var/lib/containers -p 127.0.0.1:<port>:<port> <image>`; systemd as first process needs no other flag (the base's `CMD` is `/sbin/init`; add `STOPSIGNAL SIGRTMIN+3`). `SYS_ADMIN` is for the nested mounts. `SYS_PTRACE` is because the inner runtime opens `/proc/<pid>/ns/mnt` of the target process when it executes a command in an inner container (a health check is one). No full privilege is needed. Not: no flags; without `SYS_ADMIN` the inner pod fails ("mount `proc` to `proc`: Operation not permitted"), the import fails ("lchown /etc/gshadow: invalid argument"), and so does the inner storage on the outer overlay. Not: `SYS_ADMIN` alone; every `podman exec` into an inner container fails ("Failed to read pidfile"; the runtime's log: "openat /proc/<pid>/ns/mnt: Permission denied") and so does every health check..
6. **Mask the units that fail harmlessly in a container.** Not: expecting a clean boot; `bootloader-update`, `polkit`, `systemd-oomd`, `systemd-resolved` and `var-lib-nfs-rpc_pipefs.mount` fail. Unverified: whether masking them in the image gives a clean container run; in the product repository they were not yet masked, so a container run still reported them failed..
7. **Health checks of the inner containers work with the two capabilities of rule 5.** Observed on 2026-11-27: inner containers became healthy through their declared checks, a readiness target was reached, and a failing check restarted its container (`HealthOnFailure=kill` with `Restart=always`). Not: the earlier finding that checks never passed; that was the missing second capability.
8. **Running such an image with its health check needs no full privilege; keep the options of the run in one declared list that a test refuses to exceed.** Observed on 2026-11-30 on a hosted runner: with `SYS_ADMIN`, `SYS_PTRACE`, `/dev/fuse` and volumes the engine inside reached `healthy`. The device is for the fuse overlay fallback. `--pids-limit 0` is needed: without it the inner runtime fails with "controller pids is not available under .../cgroup.controllers", although the outer container's cgroup holds `pids`; why was not read. Not: `--privileged`. Unverified: a Docker launcher whose daemon runs as root (`SYS_ADMIN` would then be real), Testcontainers inside the image.
9. Unverified: `bootc-image-builder`, a read-only root (it failed together with podman secrets), a TPM or `systemd-creds`, and a rootless inner podman under `systemctl --user`. The documentation of logically bound images says: an image is bound by a symlink in `/usr/lib/bootc/bound-images.d` to a Quadlet `.image` or `.container` file; the images are pulled at `bootc upgrade` or `bootc switch`; at `bootc install` they must be in `/var/lib/containers`; bootc cannot be run as non-root. It does not state that a booted host or root podman is needed (the earlier statement of both is dropped); none of this was run..

## Questions to answer before proposing

- Is the inner image named by its full final name in the OCI reference?
- Are both the index and the per-architecture digest kept?
- Does the container run add both capabilities, and is the stop signal set?

## Where the result goes

The image and its build to the repository's own directories. Related skills: `using-podman`, `using-quadlet`.

## Sources

- https://bootc.dev/bootc/: what bootc is, stable CLI, the ostree and composefs backends. Read 2026-12-09, bootc version none pinned (the base image ships it).
- https://bootc.dev/bootc/bootc-logically-bound-images.7.html: bound images, their symlinks, when they are pulled. Read 2026-12-09, bootc version none pinned (the base image ships it).
- https://bootc.dev/bootc/bootc-building-images.7.html: building derived images and `bootc container lint`; not read, the page answered 404, so rules 1 to 8 rest on observation. Read 2026-12-09, bootc version none pinned.
