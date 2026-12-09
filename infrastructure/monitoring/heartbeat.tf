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

# The status Worker (services/status) calls this check at the end of each run
# of its schedule. Its page says the checks have stopped after 900 s
# (requirement thePageSaysWhenTheChecksHaveStopped); the maintainer must be
# told within that same time, so the period and the grace never add up to more.
variable "status_period_seconds" {
  description = "The interval of the schedule of the status Worker."
  type        = number
  default     = 300
}

variable "status_grace_seconds" {
  description = "How long after the period a missing call is waited for before the maintainer is told."
  type        = number
  default     = 600

  validation {
    condition     = var.status_period_seconds + var.status_grace_seconds <= 900
    error_message = "The maintainer must be told within the 900 s after which the status page says the checks have stopped."
  }
}

resource "healthchecksio_check" "status" {
  name     = "status-schedule"
  desc     = "The schedule of the status Worker: it calls this address at the end of each run"
  tags     = ["status"]
  timeout  = var.status_period_seconds
  grace    = var.status_grace_seconds
  channels = [var.channel]
}

# Whoever knows this address can say "it ran": it is read from the encrypted
# state and set by hand as the secret HEARTBEAT_URL of the Worker.
output "status_ping_url" {
  description = "The address the status Worker calls when a run of its schedule has ended."
  value       = healthchecksio_check.status.ping_url
  sensitive   = true
}
