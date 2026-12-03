# The drift check runs once a day and says so here when it has run to the
# end (.github/workflows/drift.yml). When nothing arrives for a day and the
# hours of grace, the maintainer gets a message: the check has stopped, or
# the platform that runs it has disabled it (docs/runbooks/upkeep.md).

# The way the maintainer is told: the email integration of the project,
# configured by hand (configured-by-hand.yaml). Its identifier is in the
# encrypted inputs: the key that only reads cannot list the integrations.
variable "channel" {
  description = "The identifier of the integration that tells the maintainer."
  type        = string
}

resource "healthchecksio_check" "drift" {
  name     = "infrastructure-drift-check"
  desc     = "The daily drift check of the infrastructure repository"
  tags     = ["infrastructure"]
  schedule = "17 4 * * *"
  timezone = "UTC"
  # Two hours: the platform starts a scheduled run late when it is busy.
  grace    = 7200
  channels = [var.channel]
}

# Whoever knows this address can say "it ran": it is kept in the encrypted
# state and read by the drift check, never written anywhere else.
output "drift_ping_url" {
  description = "The address the drift check calls when it has run to the end."
  value       = healthchecksio_check.drift.ping_url
  sensitive   = true
}
