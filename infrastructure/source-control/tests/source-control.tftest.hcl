# Verifications of what the organization that hosts the code must hold. They
# plan the unit against a simulated provider: no credential, nothing touched.

mock_provider "github" {}
mock_provider "restapi" {}

variables {
  owner_username = "someone"
  billing_email  = "billing@example.org"
  contact_email  = "contact@example.org"

  # A simulated provider cannot import.
  adopted_repositories = []
  adopted_forks        = []
}

# Part of R21: a job gets no more than it asks for.
run "a_workflow_token_reads_by_default" {
  command = plan

  assert {
    condition     = github_actions_organization_workflow_permissions.this.default_workflow_permissions == "read"
    error_message = "The token of a workflow must read by default."
  }
}

# A workflow never approves a pull request.
run "a_workflow_token_never_approves_a_pull_request" {
  command = plan

  assert {
    condition     = !github_actions_organization_workflow_permissions.this.can_approve_pull_request_reviews
    error_message = "The token of a workflow must not be able to approve a pull request."
  }
}

# Only the actions named in the code run, and each is pinned by commit.
run "only_named_actions_run_and_each_is_pinned_by_commit" {
  command = plan

  assert {
    condition = alltrue([
      github_actions_organization_permissions.this.allowed_actions == "selected",
      github_actions_organization_permissions.this.sha_pinning_required,
      !github_actions_organization_permissions.this.allowed_actions_config[0].verified_allowed,
      !contains(github_actions_organization_permissions.this.allowed_actions_config[0].patterns_allowed, "*"),
    ])
    error_message = "Actions must be limited to a named list and pinned by commit."
  }
}

# The flaky-test analytics of the private monorepo upload through Trunk's own
# action: without it on the list, that repository's checks never start.
run "trunk_uploads_test_results" {
  command = plan

  assert {
    condition     = contains(github_actions_organization_permissions.this.allowed_actions_config[0].patterns_allowed, "trunk-io/analytics-uploader@*")
    error_message = "Trunk's uploader of test results must be on the list of allowed actions."
  }
}

run "a_member_creates_no_repository" {
  command = plan

  assert {
    condition = !anytrue([
      github_organization_settings.this.members_can_create_repositories,
      github_organization_settings.this.members_can_create_public_repositories,
      github_organization_settings.this.members_can_create_private_repositories,
    ])
    error_message = "A repository is created by the code, not by a member."
  }
}

run "a_pushed_secret_is_refused_in_every_new_repository" {
  command = plan

  assert {
    condition     = github_organization_settings.this.secret_scanning_push_protection_enabled_for_new_repositories
    error_message = "A new repository must refuse a push that carries a secret."
  }
}

# R20: the main branch changes only through a pull request whose checks
# pass, is never rewritten or deleted, and holds signed commits only.
run "test_R20_main_branch_protected" {
  command = plan

  assert {
    condition = alltrue([
      for name in ["cocreiamo-main", "cocreiamo-private-main"] : alltrue([
        github_repository_ruleset.this[name].enforcement == "active",
        github_repository_ruleset.this[name].conditions[0].ref_name[0].include == tolist(["~DEFAULT_BRANCH"]),
        github_repository_ruleset.this[name].rules[0].required_signatures,
        github_repository_ruleset.this[name].rules[0].non_fast_forward,
        github_repository_ruleset.this[name].rules[0].deletion,
        length(github_repository_ruleset.this[name].rules[0].pull_request) == 1,
      ])
    ])
    error_message = "The main branch must require a pull request, passing checks and signed commits, and refuse rewriting and deletion."
  }
  assert {
    condition     = alltrue([for name in ["cocreiamo-main", "cocreiamo-private-main"] : [for a in github_repository_ruleset.this[name].bypass_actors : "${a.actor_type}/${a.bypass_mode}"] == ["OrganizationAdmin/pull_request"]])
    error_message = "Nobody bypasses the rules of a main branch but the owners of the organization, through a pull request."
  }
  assert {
    condition = alltrue([
      for name in ["cocreiamo-main"] :
      length(github_repository_ruleset.this[name].rules[0].required_status_checks[0].required_check) > 0
    ])
    error_message = "The main branch of a repository that has checks must require them."
  }
}

# The standard of the organization is the squash merge; the private monorepo
# also allows the merge commit, so that an import keeps its history (decision
# 2026-12-04-the-private-monorepo-also-merges-with-a-merge-commit). Any other
# main rule that allows the merge commit or the rebase is a difference.
run "every_main_rule_merges_by_squash_only" {
  command = plan

  assert {
    condition = alltrue([
      for name, rule in github_repository_ruleset.this :
      toset(rule.rules[0].pull_request[0].allowed_merge_methods) == toset(contains(["cocreiamo-private-main", "knowledge-main", "rogita-main"], name) ? ["merge", "squash"] : ["squash"])
      if length(rule.rules[0].pull_request) > 0
    ])
    error_message = "A main rule allows the squash merge only."
  }
}

run "integration_branches_never_rewritten" {
  command = plan

  assert {
    condition = alltrue([
      for name, rule in github_repository_ruleset.this : alltrue([
        rule.name == "integration",
        rule.enforcement == "active",
        rule.rules[0].required_signatures,
        rule.rules[0].non_fast_forward,
        rule.rules[0].deletion,
        length(rule.rules[0].pull_request) == 0,
        length(rule.rules[0].required_status_checks) == 1,
        length(rule.bypass_actors) == 0,
      ]) if endswith(name, "-integration")
    ])
    error_message = "An integration branch must refuse rewriting and deletion, take signed commits only and require a check, with nobody bypassing."
  }
}

run "test_acting_credentials_live_where_only_the_default_branch_enters" {
  command = plan

  assert {
    condition = alltrue([
      for environment in [github_repository_environment.updates, github_repository_environment.client_sites, github_repository_environment.mirror] :
      environment.deployment_branch_policy[0].custom_branch_policies && !environment.deployment_branch_policy[0].protected_branches
    ])
    error_message = "Every Environment that holds a credential which acts must be entered only by its custom branch rule."
  }

  assert {
    condition = alltrue([
      for policy in [github_repository_environment_deployment_policy.updates_from_main, github_repository_environment_deployment_policy.client_sites_from_main, github_repository_environment_deployment_policy.mirror_from_main] :
      policy.branch_pattern == "main"
    ])
    error_message = "The branch rule of every Environment that holds a credential which acts must name the default branch only."
  }
}

# The branch that claims a work record is never rewritten, and nobody
# bypasses this. It may be deleted: it is the head of its pull request.
run "a_work_claim_is_never_rewritten" {
  command = plan

  assert {
    condition = length(github_repository_ruleset.work_branches) > 0 && alltrue([
      for rule in github_repository_ruleset.work_branches : alltrue([
        rule.enforcement == "active",
        rule.rules[0].non_fast_forward,
        rule.rules[0].deletion != true,
        rule.conditions[0].ref_name[0].include == tolist(["refs/heads/work/**"]),
        length(rule.bypass_actors) == 0,
      ])
    ])
    error_message = "A branch work/** must refuse rewriting, may be deleted, and nobody bypasses this."
  }
}

# The review of the code owners is not required anywhere for now (founder
# decision of 2026-12-03): the founder's own pull requests would wait for an
# approval nobody else can give. The work record
# `return-code-owner-review-when-the-ai-author-opens-the-pull-requests` brings
# it back, and then this run asserts it on architecture and .github again.
run "no_main_rule_requires_the_review_of_the_code_owners_yet" {
  command = plan

  assert {
    condition = alltrue([
      for name, rule in github_repository_ruleset.this :
      !rule.rules[0].pull_request[0].require_code_owner_review
      if length(rule.rules[0].pull_request) > 0
    ])
    error_message = "No main rule may require the review of the code owners until the pull requests are opened by the AI author identity."
  }
}

# The platform's own merge queue is used where it exists: every public
# repository whose checks report there. A private repository on the Team plan
# has none, and a repository whose workflows do not run in the queue would
# wait for ever.
run "the_merge_queue_is_on_where_it_exists_and_the_checks_report_in_it" {
  command = plan

  assert {
    condition = alltrue([
      for name in ["cocreiamo-main"] :
      length(github_repository_ruleset.this[name].rules[0].merge_queue) == 1
    ])
    error_message = "The main rule of a public repository whose checks report in the queue must use the merge queue."
  }
  assert {
    condition     = length(github_repository_ruleset.this["cocreiamo-private-main"].rules[0].merge_queue) == 0
    error_message = "A private repository on the Team plan has no merge queue."
  }
}

# CODEOWNERS names a team, and the platform honours a team only if it can
# write to the repository: every repository with a main rule gives it that.
run "the_founder_team_can_write_where_it_owns_paths" {
  command = plan

  assert {
    condition = alltrue([
      github_team.founder.privacy == "closed",
      github_team_membership.founder.role == "maintainer",
      length(github_team_repository.founder) == length(toset([for rule in local.rules : rule.repository])),
      alltrue([for name, access in github_team_repository.founder : access.permission == "push"]),
    ])
    error_message = "The founder team must write to every repository that has a main rule."
  }
}

# A repository born from the code is public, created empty (the history of what
# moves into it is pushed as it is), with issues off, never destroyed by a
# plan, and its merge settings left to repositories.json (ADR-0019).
run "the_monorepo_is_created_public_and_empty_by_the_code" {
  command = plan

  assert {
    condition = alltrue([
      github_repository.created["cocreiamo"].name == "cocreiamo",
      github_repository.created["cocreiamo"].description == "The organization's monorepo",
      github_repository.created["cocreiamo"].visibility == "public",
      !github_repository.created["cocreiamo"].auto_init,
      !github_repository.created["cocreiamo"].has_issues,
      github_repository.created["cocreiamo"].vulnerability_alerts,
      github_repository.created["cocreiamo"].archive_on_destroy,
    ])
    error_message = "The monorepo must be created public, empty, with issues off and the dependency alerts on."
  }

  assert {
    condition     = github_repository.created["cocreiamo"].allow_forking && !github_repository.created["cocreiamo-private"].allow_forking
    error_message = "Only a public repository allows forks: the organization refuses forking of a private one, and an update that asks it fails."
  }
}

# The rule of the monorepo's main branch is the standard one with its required
# check and the merge queue, enforced now that its history is pushed.
run "the_monorepo_main_rule_is_enforced" {
  command = plan

  assert {
    condition = alltrue([
      github_repository_ruleset.this["cocreiamo-main"].repository == "cocreiamo",
      github_repository_ruleset.this["cocreiamo-main"].rules[0].required_signatures,
      github_repository_ruleset.this["cocreiamo-main"].rules[0].non_fast_forward,
      github_repository_ruleset.this["cocreiamo-main"].rules[0].deletion,
      github_repository_ruleset.this["cocreiamo-main"].rules[0].pull_request[0].allowed_merge_methods == tolist(["squash"]),
      github_repository_ruleset.this["cocreiamo-main"].rules[0].required_status_checks[0].required_check[*].context == tolist(["required"]),
      length(github_repository_ruleset.this["cocreiamo-main"].rules[0].merge_queue) == 1,
      github_repository_ruleset.this["cocreiamo-main"].bypass_actors[*].bypass_mode == tolist(["pull_request"]),
      github_repository_ruleset.this["cocreiamo-main"].enforcement == "active",
    ])
    error_message = "The monorepo's main rule must be the standard one, enforced once its history is in."
  }
  assert {
    condition = alltrue([
      github_repository_ruleset.this["cocreiamo-private-main"].repository == "cocreiamo-private",
      github_repository_ruleset.this["cocreiamo-private-main"].enforcement == "active",
      github_repository_ruleset.this["cocreiamo-private-main"].rules[0].required_status_checks[0].required_check[*].context == tolist(["check", "names"]),
      github_repository.created["cocreiamo-private"].visibility == "private",
      github_repository.created["cocreiamo-private"].has_issues == false,
      github_repository.created["cocreiamo-private"].has_wiki == false,
      github_repository_ruleset.work_branches["cocreiamo-private"].enforcement == "active",
      github_team_repository.founder["cocreiamo-private"].permission == "push",
    ])
    error_message = "The private monorepo must be private, enforced at once, with the work-branch rule and the founder team on it."
  }
  assert {
    condition     = github_repository_ruleset.work_branches["cocreiamo"].enforcement == "active" && github_team_repository.founder["cocreiamo"].permission == "push"
    error_message = "The monorepo must have the work-branch rule and the founder team on it."
  }
}

run "the_audit_archive_environment_admits_only_main" {
  command = plan

  assert {
    condition = alltrue([
      github_repository_environment.audit_archive.deployment_branch_policy[0].custom_branch_policies,
      !github_repository_environment.audit_archive.deployment_branch_policy[0].protected_branches,
      github_repository_environment_deployment_policy.audit_archive_from_main.branch_pattern == "main",
      github_actions_environment_variable.audit_archive_identity.value != "pipeline-plan@${var.platform_project}.iam.gserviceaccount.com",
    ])
    error_message = "The Environment of the writer of the audit archive admits only the main branch, and is not the identity of a pull request."
  }
}

run "the_audit_archive_environment_admits_only_main_detects_violation" {
  command = plan

  variables {
    audit_archive_branch = "*"
  }

  expect_failures = [var.audit_archive_branch]
}

# Every deploy of a site of a tenant, the personal site included, runs
# from an Environment of the private monorepo that only the main branch enters,
# one per site, named by the tenant's codename (ADR-0011).
run "each_private_site_deploy_is_entered_from_main_only" {
  command = plan

  assert {
    condition = toset(keys(github_repository_environment.private_site_deploy)) == toset([
      "deploy-mellow-river",
      "deploy-nimble-harbor",
      "deploy-silver-falcon",
    ])
    error_message = "There is one Environment per client site, named deploy-<codename>, the personal site included."
  }

  assert {
    condition = alltrue([
      for environment in values(github_repository_environment.private_site_deploy) : alltrue([
        environment.repository == "cocreiamo-private",
        environment.deployment_branch_policy[0].custom_branch_policies,
        !environment.deployment_branch_policy[0].protected_branches,
      ])
    ])
    error_message = "Each site Environment of the private monorepo is entered by a custom branch rule alone."
  }

  assert {
    condition     = toset(keys(github_repository_environment_deployment_policy.private_site_deploy_from_main)) == toset(keys(github_repository_environment.private_site_deploy))
    error_message = "Each site Environment has exactly one branch rule."
  }

  assert {
    condition = alltrue([
      for policy in values(github_repository_environment_deployment_policy.private_site_deploy_from_main) :
      policy.branch_pattern == "main"
    ])
    error_message = "The branch rule of each site Environment names the main branch alone."
  }
}

run "a_site_deploy_cannot_be_opened_to_another_branch" {
  command = plan

  variables {
    private_site_deploy_branch = "*"
  }

  expect_failures = [var.private_site_deploy_branch]
}

# The green refs and the release tags of the components are never deleted or
# moved, for everyone.
run "green_refs_and_release_tags_are_never_moved_or_deleted" {
  command = plan

  assert {
    condition = alltrue([
      github_repository_ruleset.green_refs["cocreiamo"].enforcement == "active",
      github_repository_ruleset.green_refs["cocreiamo"].conditions[0].ref_name[0].include == tolist(["refs/heads/green/**"]),
      github_repository_ruleset.green_refs["cocreiamo"].rules[0].non_fast_forward,
      github_repository_ruleset.green_refs["cocreiamo"].rules[0].deletion,
      github_repository_ruleset.release_tags["cocreiamo"].enforcement == "active",
      github_repository_ruleset.release_tags["cocreiamo"].target == "tag",
      github_repository_ruleset.release_tags["cocreiamo"].conditions[0].ref_name[0].include == tolist(["refs/tags/*-v*"]),
      github_repository_ruleset.release_tags["cocreiamo"].rules[0].non_fast_forward,
      github_repository_ruleset.release_tags["cocreiamo"].rules[0].deletion,
      length(github_repository_ruleset.green_refs["cocreiamo"].bypass_actors) == 0,
      length(github_repository_ruleset.release_tags["cocreiamo"].bypass_actors) == 0,
    ])
    error_message = "The green refs and the release tags must be refused deletion and force push, with no bypass."
  }
}

# Every public repository takes reports of vulnerabilities privately, where
# SECURITY.md sends reporters.
run "test_every_public_repository_takes_private_vulnerability_reports" {
  command = plan

  assert {
    condition = alltrue([
      for name, repository in github_repository.created :
      repository.visibility != "public" || (
        contains(keys(restapi_object.private_vulnerability_reporting), name) &&
        jsondecode(restapi_object.private_vulnerability_reporting[name].data).enabled
      )
    ])
    error_message = "Every public repository must take reports of vulnerabilities privately."
  }
}

run "test_every_public_repository_takes_private_vulnerability_reports_detects_violation" {
  command = plan

  variables {
    private_vulnerability_reporting = false
  }

  expect_failures = [var.private_vulnerability_reporting]
}

# The forks the organization keeps are declared by the code, each under the
# name of its upstream (decision 2026-12-09-a-fork-keeps-the-name-of-its-upstream),
# and none is ever destroyed by a plan.
run "every_fork_is_declared_by_the_code" {
  command = plan

  assert {
    condition     = length(github_repository.fork) == 29
    error_message = "The 29 forks of the organization must be declared."
  }

  assert {
    condition     = alltrue([for key, fork in github_repository.fork : fork.name == key])
    error_message = "A fork must carry the name of its upstream."
  }
}

# The break-glass of the owners: the rule of each main branch names the role of the organization's owners as
# the one actor that bypasses it, in the mode pull_request; every other rule of the code has no bypass.
run "test_the_owners_bypass_a_main_rule_only_through_a_pull_request" {

run "the_adopted_private_repositories_are_described" {
  command = plan

  assert {
    condition = alltrue([
# The two private repositories adopted on 2026-12-12 are described like the
# private monorepo, with no required check while they have no workflow.
run "the_adopted_private_repositories_are_described" {
  command = plan

  assert {
    condition = alltrue([
      for name, rule in github_repository_ruleset.this :
      jsonencode([for a in rule.bypass_actors : "${a.actor_type}/${a.bypass_mode}"]) == (contains(["cocreiamo-main", "cocreiamo-private-main"], name) ? jsonencode(["OrganizationAdmin/pull_request"]) : jsonencode([]))
    ])
    error_message = "A main rule lets only the role of the organization's owners bypass it, and only in the mode pull_request."
  }
  assert {
    condition = alltrue(concat(
      [for rule in github_repository_ruleset.green_refs : length(rule.bypass_actors) == 0],
      [for rule in github_repository_ruleset.release_tags : length(rule.bypass_actors) == 0],
      [for rule in github_repository_ruleset.mirror : length(rule.bypass_actors) == 0],
      [for rule in github_repository_ruleset.work_branches : length(rule.bypass_actors) == 0],
    ))
    error_message = "The rules that only forbid rewriting or deleting have no bypass."
  }
}

# The companion: the modes that make the way out a standing one, or one that leaves no entry in the log, are
# refused before anything is planned.
run "test_the_owners_bypass_a_main_rule_only_through_a_pull_request_detects_violation" {
  command = plan

  variables {
    break_glass_bypass_mode = "always"
  }

  expect_failures = [var.break_glass_bypass_mode]
}

run "the_adopted_private_repositories_are_described" {
  command = plan

  assert {
    condition = alltrue([
      for name in ["knowledge", "rogita"] : alltrue([
        github_repository.created[name].visibility == "private",
        !github_repository.created[name].allow_forking,
        !github_repository.created[name].has_issues,
        !github_repository.created[name].has_wiki,
        github_repository_ruleset.this["${name}-main"].repository == name,
        github_repository_ruleset.this["${name}-main"].enforcement == "active",
        github_repository_ruleset.this["${name}-main"].rules[0].required_signatures,
        github_repository_ruleset.this["${name}-main"].rules[0].non_fast_forward,
        github_repository_ruleset.this["${name}-main"].rules[0].deletion,
        length(github_repository_ruleset.this["${name}-main"].rules[0].required_status_checks) == 0,
        github_repository_ruleset.work_branches[name].enforcement == "active",
        github_team_repository.founder[name].permission == "push",
      ])
    ])
    error_message = "knowledge and rogita must be private, with the main rule and the work-branch rule and the founder team."
  }
}
