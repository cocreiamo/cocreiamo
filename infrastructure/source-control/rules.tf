# The rules of the protected branches (requirement R20): a branch changes
# only through a pull request whose checks pass, its history is never
# rewritten or deleted, and every commit on it is signed. Nobody
# bypasses the rules of a main branch.
#
# The settings of a repository are not here: the platform shows how a
# repository merges pull requests only to an identity that can write to it,
# and the identity that plans cannot (configured-by-hand.yaml).

locals {
  # The repositories whose main rule requires the review of the code owners.
  # None for now (founder decision of 2026-12-03, "si a tutto"): the founder
  # owns the governance paths of architecture and .github through CODEOWNERS
  # (the team `founder`), but where CODEOWNERS owns every path the rule holds
  # back a change that the founder's own account opens, since nobody else can
  # approve it (ADR-0006). It comes back when the pull requests of those
  # repositories are opened by the identity of the AI author App and judged by
  # the reviewer identity, which alone writes the verdict check: work record
  # `work/2026-12-03-return-code-owner-review-for-the-ai-author-pull-requests.md`.
  # A repository is added here with one word when it comes back.
  code_owner_review_repositories = []

  # The long-lived branches on which a repository integrates work before it
  # reaches main: never rewritten or deleted, every commit signed. No pull
  # request is required, so that main can be merged into one. The same rule
  # for every repository listed: a repository is added with one line.
  # The heavy verdict is required where the work is integrated too, not
  # only on the default branch.
  integration_branches = {}

  # The repositories created empty, whose history is still to be pushed: the
  # rule of their main branch is described but not enforced, because it asks
  # for a pull request, and a pull request needs a main to merge into (seen on
  # 2026-12-01). When the history is in, the name is removed here, by a pull
  # request, and the rule is enforced. None now: the history of the monorepo
  # is in (founder decision of 2026-12-04, work record
  # `work/2026-12-04-protect-the-main-branch-of-the-public-monorepo.md`).
  history_pending_repositories = []

  rules = merge(local.main_rules, {
    for repository, integration in local.integration_branches :
    "${repository}-integration" => {
      repository    = repository
      name          = "integration"
      branches      = [for branch in integration.branches : "refs/heads/${branch}"]
      merge_methods = null
      checks        = integration.checks
      up_to_date    = false
      queue         = false
    }
  })

  main_rules = {
    # The organization's monorepo: a pull request, the one required check of
    # its CI (`required` of ci.yml, which passes when every job that ran
    # passed), the merge queue (ci.yml runs on `merge_group`), no force push
    # or deletion, signed commits.
    cocreiamo-main = {
      repository    = "cocreiamo"
      name          = "main"
      branches      = ["~DEFAULT_BRANCH"]
      merge_methods = ["squash"]
      checks        = ["required"]
      up_to_date    = false
      queue         = true
    }
    # The private monorepo: a pull request, the review of its threads and the
    # checks `check` and `names` of its workflows (decision
    # 2026-12-05-the-pipeline-manages-its-own-edge-tokens). Its history is
    # already in, so the rule is enforced at once, and the platform's queue is not
    # available to a private repository on the Team plan (decision of
    # 2026-12-03; Trunk.io is on the list of allowed providers for it).
    cocreiamo-private-main = {
      repository = "cocreiamo-private"
      name       = "main"
      branches   = ["~DEFAULT_BRANCH"]
      # An import keeps its history only through a merge commit (decision
      # 2026-12-04-the-private-monorepo-also-merges-with-a-merge-commit).
      merge_methods = ["squash", "merge"]
      checks        = ["check", "names"]
      up_to_date    = false
      queue         = false
    }
    # The product: merged through a queue, which tests each change on top of
    # the ones before it. Squash only, like every other repository: no decision
    # asks for another method (it allowed all three until 2026-12-03).
    anima-main = {
      repository    = "anima"
      name          = "main"
      branches      = ["~DEFAULT_BRANCH"]
      merge_methods = ["squash"]
      checks = [
        "check / check",
        "reuse / reuse",
        "pull-request / Conventional Commits title",
        "pull-request / Dependency review",
        # Without it a change enters main through the queue with these
        # tests failed: it happened once.
        "System tests",
      ]
      up_to_date = false
      queue      = true
    }
  }
}

resource "github_repository_ruleset" "this" {
  for_each = local.rules

  repository  = try(github_repository.created[each.value.repository].name, each.value.repository)
  name        = each.value.name
  target      = "branch"
  enforcement = contains(local.history_pending_repositories, each.value.repository) ? "disabled" : "active"

  conditions {
    ref_name {
      include = each.value.branches
      exclude = []
    }
  }

  rules {
    required_signatures = true
    non_fast_forward    = true
    deletion            = true

    # No approval is required: the only maintainer cannot approve their own
    # pull request (ADR-0006). Open conversations are resolved first.
    dynamic "pull_request" {
      for_each = each.value.merge_methods == null ? [] : [each.value.merge_methods]

      content {
        allowed_merge_methods             = pull_request.value
        required_approving_review_count   = 0
        required_review_thread_resolution = true
        dismiss_stale_reviews_on_push     = false
        require_code_owner_review         = contains(local.code_owner_review_repositories, each.value.repository)
        require_last_push_approval        = false
      }
    }

    dynamic "required_status_checks" {
      for_each = length(each.value.checks) > 0 ? [each.value.checks] : []

      content {
        strict_required_status_checks_policy = each.value.up_to_date
        do_not_enforce_on_create             = false

        dynamic "required_check" {
          for_each = required_status_checks.value

          content {
            context = required_check.value
          }
        }
      }
    }

    dynamic "merge_queue" {
      for_each = each.value.queue ? [1] : []

      content {
        merge_method                      = "SQUASH"
        grouping_strategy                 = "ALLGREEN"
        check_response_timeout_minutes    = 60
        max_entries_to_build              = 5
        max_entries_to_merge              = 5
        min_entries_to_merge              = 1
        min_entries_to_merge_wait_minutes = 0
      }
    }
  }
}

# The rule of the repository archived on 2026-12-05, held apart for one apply
# so that the next change can forget it without touching the platform: a
# removed block names a resource, never one instance of it (work item
# 2026-12-05-let-go-of-the-archived-personal-site-repository). Same body as
# `this`; it goes with the next change.
locals {
  archived_rules = {
    iambilotta-www-main = {
      repository    = "iambilotta-www"
      name          = "main"
      branches      = ["~DEFAULT_BRANCH"]
      merge_methods = ["squash"]
      checks        = ["check / check", "site / site"]
      up_to_date    = false
      queue         = false
    }
  }
}

moved {
  from = github_repository_ruleset.this["iambilotta-www-main"]
  to   = github_repository_ruleset.archived["iambilotta-www-main"]
}

resource "github_repository_ruleset" "archived" {
  for_each = local.archived_rules

  repository  = try(github_repository.created[each.value.repository].name, each.value.repository)
  name        = each.value.name
  target      = "branch"
  enforcement = contains(local.history_pending_repositories, each.value.repository) ? "disabled" : "active"

  conditions {
    ref_name {
      include = each.value.branches
      exclude = []
    }
  }

  rules {
    required_signatures = true
    non_fast_forward    = true
    deletion            = true

    # No approval is required: the only maintainer cannot approve their own
    # pull request (ADR-0006). Open conversations are resolved first.
    dynamic "pull_request" {
      for_each = each.value.merge_methods == null ? [] : [each.value.merge_methods]

      content {
        allowed_merge_methods             = pull_request.value
        required_approving_review_count   = 0
        required_review_thread_resolution = true
        dismiss_stale_reviews_on_push     = false
        require_code_owner_review         = contains(local.code_owner_review_repositories, each.value.repository)
        require_last_push_approval        = false
      }
    }

    dynamic "required_status_checks" {
      for_each = length(each.value.checks) > 0 ? [each.value.checks] : []

      content {
        strict_required_status_checks_policy = each.value.up_to_date
        do_not_enforce_on_create             = false

        dynamic "required_check" {
          for_each = required_status_checks.value

          content {
            context = required_check.value
          }
        }
      }
    }

    dynamic "merge_queue" {
      for_each = each.value.queue ? [1] : []

      content {
        merge_method                      = "SQUASH"
        grouping_strategy                 = "ALLGREEN"
        check_response_timeout_minutes    = 60
        max_entries_to_build              = 5
        max_entries_to_merge              = 5
        min_entries_to_merge              = 1
        min_entries_to_merge_wait_minutes = 0
      }
    }
  }
}


# The branch that claims a work record is `work/<record>` and stays as visible
# proof of the claim (work item `2026-12-03-protect-work-branches` of .github):
# it is never force pushed. Deletion is allowed: the claim is the head of its
# pull request and is deleted after the merge. The same for everyone, with no
# bypass: the owner of a claim only adds commits, so it never needs to rewrite,
# and who bypasses a ruleset is shown only to an identity that can write it, so
# the plan would differ at every plan (GAP-009). No pull request, check or
# signature is required here: the claim is pushed first and the work
# follows, so the merge queue is untouched. A repository is added with one
# line when it adopts `work/`.
resource "github_repository_ruleset" "work_branches" {
  for_each = toset(["anima", "cocreiamo", "cocreiamo-private"])

  repository  = try(github_repository.created[each.key].name, each.key)
  name        = "work-branches"
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["refs/heads/work/**"]
      exclude = []
    }
  }

  rules {
    non_fast_forward = true
  }
}

# The green refs of the components (`green/<folder>`, decision
# 2026-12-04-components-are-released-independently-from-their-own-green): a
# green ref only advances, so it is never force pushed or deleted. No pull
# request is asked, because a promotion opens none. Who may create or move it
# is not bound here: the platform shows who bypasses a ruleset only to an
# identity that can write it (GAP-009), so the plan would differ at every
# plan.
resource "github_repository_ruleset" "green_refs" {
  for_each = toset(["cocreiamo"])

  repository  = try(github_repository.created[each.key].name, each.key)
  name        = "green-refs"
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["refs/heads/green/**"]
      exclude = []
    }
  }

  rules {
    non_fast_forward = true
    deletion         = true
  }
}

# The release tags of the components (`<component>-v<semver>`, the
# baseline of a release): never deleted or moved, for everyone, with no bypass
# (GAP-009).
resource "github_repository_ruleset" "release_tags" {
  for_each = toset(["cocreiamo"])

  repository  = try(github_repository.created[each.key].name, each.key)
  name        = "release-tags"
  target      = "tag"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["refs/tags/*-v*"]
      exclude = []
    }
  }

  rules {
    non_fast_forward = true
    deletion         = true
  }
}

# The rule of the product's promoted branch is configured by hand
# (configured-by-hand.yaml, GAP-009). This lets go of it without touching it.
removed {
  from = github_repository_ruleset.promoted

  lifecycle {
    destroy = false
  }
}
