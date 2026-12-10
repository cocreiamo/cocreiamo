# What every cell relies on: the constants, and a refusal while a value of the
# platform is not written. No provider, nothing touched.

run "a_filled_contract_gives_every_value" {
  command = plan

  variables {
    constants_file = "tests/filled.json"
  }

  assert {
    condition     = output.account_id == "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" && output.folder == "000000000000"
    error_message = "A written value is given as it is."
  }
  assert {
    condition     = output.sites_worker == "sites" && output.status_worker == "status" && output.mail_configuration_set == "default"
    error_message = "The names of the platform's parts are constants of the code."
  }
  assert {
    condition     = length(output.unfilled) == 0
    error_message = "A complete contract has no empty value."
  }
}

run "an_empty_value_is_refused_and_not_used" {
  command = plan

  variables {
    constants_file = "tests/unfilled.json"
  }

  expect_failures = [output.account_id, output.registry_namespace_id, output.sending_account, output.folder]
}

run "the_shipped_file_has_every_key" {
  command = plan

  variables {
    constants_file = "contract.json"
  }

  assert {
    condition     = length(output.unfilled) == 0
    error_message = "The shipped contract has every value written: write the four values in contract.json and commit it."
  }
}
