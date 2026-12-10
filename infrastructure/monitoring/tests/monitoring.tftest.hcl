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

run "test_a_stopped_status_schedule_is_noticed_within_the_threshold" {
  command = plan

  assert {
    condition     = healthchecksio_check.status.timeout == 300
    error_message = "The heartbeat expects a call at each run of the schedule, every five minutes."
  }
  assert {
    condition     = healthchecksio_check.status.timeout + healthchecksio_check.status.grace <= 900
    error_message = "A schedule that stopped must be noticed within the time after which the page says so."
  }
  assert {
    condition     = length(healthchecksio_check.status.channels) == 1
    error_message = "Somebody must be told."
  }
}

run "test_a_stopped_status_schedule_is_noticed_within_the_threshold_detects_violation" {
  command = plan

  variables {
    status_grace_seconds = 3600
  }

  expect_failures = [var.status_grace_seconds]
}

run "every_scheduled_workflow_is_noticed_when_it_stops" {
  command = plan

  assert {
    condition     = length(healthchecksio_check.workflow) == 14
    error_message = "Each scheduled workflow has its check."
  }
  assert {
    condition     = alltrue([for check in healthchecksio_check.workflow : check.grace <= 6 * 3600 && length(check.channels) == 1])
    error_message = "A schedule that stopped must be noticed within hours, and somebody must be told."
  }
}
