# The names of the infrastructure

`names.cue` is the one place where the OpenTofu code of this folder takes the names it shares with the
rest of the organization (the Workers, the Environments, the buckets of the backups). The files that
carry them, `*.generated.json`, are written by `mise run generate` (each an entry of its own in `generated/` at the root);
the HCL reads them with `jsondecode(file(...))` and writes no name of its own.
