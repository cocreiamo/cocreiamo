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

# The other scheduled workflows say so the same way (.github/workflows/heartbeat.yml): one
# check each, named like the workflow file, with the schedule of its cron. The grace is longer
# than the run can last (the timeout of its jobs) plus the late start of a busy platform.
# The guard `scheduledHeartbeat` compares this table with the workflows.
locals {
  workflow_heartbeats = {
    "audit-log"   = { schedule = "41 4 * * *", grace = 7200 }
    "backup"      = { schedule = "17 2 * * *", grace = 14400 }
    "codeql"      = { schedule = "17 4 * * 1", grace = 7200 }
    "due"         = { schedule = "41 5 * * *", grace = 7200 }
    "fuzzing"     = { schedule = "11 3 * * 4", grace = 7200 }
    "interfaces"  = { schedule = "17 4 * * *", grace = 7200 }
    "mirror"      = { schedule = "41 * * * *", grace = 3600 }
    "osv-scanner" = { schedule = "41 5 * * 2", grace = 7200 }
    "readiness"   = { schedule = "47 5 * * 1", grace = 7200 }
    "scorecard"   = { schedule = "17 5 * * 1", grace = 7200 }
    "trivy"       = { schedule = "29 4 * * 3", grace = 7200 }
    "updates"     = { schedule = "23 4 * * *", grace = 7200 }
    "weekly"      = { schedule = "23 5 * * 1", grace = 7200 }
    "zap"         = { schedule = "37 3 * * 5", grace = 7200 }
  }
}

resource "healthchecksio_check" "workflow" {
  for_each = local.workflow_heartbeats

  name     = "workflow-${each.key}"
  desc     = "The scheduled workflow ${each.key} of the monorepo"
  tags     = ["monorepo", "workflow"]
  schedule = each.value.schedule
  timezone = "UTC"
  grace    = each.value.grace
  channels = [var.channel]
}

# One object, workflow name to address, handed to the Environment `updates` as the secret
# HEARTBEAT_URLS by mise-tasks/pipeline/heartbeat-handover.
output "workflow_ping_urls" {
  description = "The address each scheduled workflow calls when it has run to the end."
  value       = { for name, check in healthchecksio_check.workflow : name => check.ping_url }
  sensitive   = true
}
