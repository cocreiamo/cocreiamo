# The heartbeat of the drift check (ADR-0003, ADR-0010): something outside
# the platform that runs the check says so when the check stops running.

include "root" {
  path = find_in_parent_folders("root.hcl")
}

# GAP-008: the key of the service that only reads cannot read a check back,
# so every plan made by the pipeline would show the check as missing. The
# unit is therefore left out of the runs of the pipeline: it was applied
# once, by hand, and a change to the check is made by hand
# (configured-by-hand.yaml). The drift check still reads the address it
# calls from the encrypted state of this unit.
exclude {
  if      = true
  actions = ["all"]
}

# An identifier, which is not public (ADR-0008).
inputs = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/inputs.enc.yaml"))
