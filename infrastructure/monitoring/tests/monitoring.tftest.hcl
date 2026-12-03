# Verifications of what the heartbeat must hold. They plan the unit against
# a simulated provider: no credential, nothing touched.

mock_provider "healthchecksio" {}

variables {
  channel = "00000000-0000-0000-0000-000000000000"
}

# Part of R29: the comparison runs at least once a day, and its silence is
# noticed within a day and a few hours.
run "a_silent_drift_check_is_noticed_within_a_day" {
  command = plan

  assert {
    condition     = healthchecksio_check.drift.schedule == "17 4 * * *"
    error_message = "The heartbeat expects the drift check at the time the workflow runs."
  }
  assert {
    condition     = healthchecksio_check.drift.grace <= 6 * 3600
    error_message = "A check that stopped must be noticed within hours, not days."
  }
  assert {
    condition     = length(healthchecksio_check.drift.channels) == 1
    error_message = "Somebody must be told."
  }
}
