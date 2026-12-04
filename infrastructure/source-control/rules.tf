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
  # request, and the rule is enforced.
  history_pending_repositories = ["cocreiamo"]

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
    # This repository: squash only, through the merge queue (the native one of
    # the platform, available to the public repositories of an organization:
    # decision of 2026-12-03). A branch need not be up to date: after every
    # merge the pipeline plans every unit again (ADR-0007).
    infrastructure-main = {
      repository    = "infrastructure"
      name          = "main"
      branches      = ["~DEFAULT_BRANCH"]
      merge_methods = ["squash"]
      checks        = ["check", "Conventional Commits title", "Dependency review"]
      up_to_date    = false
      queue         = true
    }
    # The repository that publishes: it has no check of its own yet (a
    # workflow that checks a pull request, reporting in the merge queue too, is
    # to be written there, and its name added here: work record
    # `work/2026-12-03-require-the-shared-checks-on-the-repositories-that-lack-them.md`),
    # and a change reaches it from a fork (the rule below). No queue until its
    # workflows report there.
    publish-main = {
      repository    = "publish"
      name          = "main"
      branches      = ["~DEFAULT_BRANCH"]
      merge_methods = ["squash"]
      checks        = []
      up_to_date    = false
      queue         = false
    }
    # The Worker that serves the sites.
    sites-main = {
      repository    = "sites"
      name          = "main"
      branches      = ["~DEFAULT_BRANCH"]
      merge_methods = ["squash"]
      checks = [
        "check / check",
        "pull-request / Conventional Commits title",
        "pull-request / Dependency review",
      ]
      up_to_date = false
      queue      = true
    }
    # The Worker that gives a build the credentials to write the cache.
    build-cache-main = {
      repository    = "build-cache"
      name          = "main"
      branches      = ["~DEFAULT_BRANCH"]
      merge_methods = ["squash"]
      checks = [
        "check / check",
        "pull-request / Conventional Commits title",
        "pull-request / Dependency review",
      ]
      up_to_date = false
      queue      = true
    }
    # The Worker that checks the sites and serves their status pages.
    status-main = {
      repository    = "status"
      name          = "main"
      branches      = ["~DEFAULT_BRANCH"]
      merge_methods = ["squash"]
      checks = [
        "check / check",
        "pull-request / Conventional Commits title",
        "pull-request / Dependency review",
      ]
      up_to_date = false
      queue      = true
    }
    # The organization's architecture repository (documents only): the shared
    # checks, squash only.
    architecture-main = {
      repository    = "architecture"
      name          = "main"
      branches      = ["~DEFAULT_BRANCH"]
      merge_methods = ["squash"]
      checks = [
        "check / check",
        "pull-request / Conventional Commits title",
        "pull-request / Dependency review",
      ]
      up_to_date = false
      queue      = true
    }
    # The shared repository: its own CI calls the check and the REUSE workflows
    # (it runs no pull-request checks yet: same work record as the publisher's),
    # squash only, through the queue (its CI runs on `merge_group`).
    dotgithub-main = {
      repository    = ".github"
      name          = "main"
      branches      = ["~DEFAULT_BRANCH"]
      merge_methods = ["squash"]
      checks        = ["check / check", "reuse / reuse"]
      up_to_date    = false
      queue         = true
    }
    # The organization's monorepo, created empty by this code. It has no
    # workflow yet, so no check is required and no queue is used until its first
    # check exists: the names of the shared checks ("check / check",
    # "pull-request / Conventional Commits title", "pull-request / Dependency
    # review") and the queue are added then (work record
    # `work/2026-12-03-require-the-shared-checks-on-the-repositories-that-lack-them.md`).
    cocreiamo-main = {
      repository    = "cocreiamo"
      name          = "main"
      branches      = ["~DEFAULT_BRANCH"]
      merge_methods = ["squash"]
      checks        = []
      up_to_date    = false
      queue         = false
    }
    # The sites it serves: each calls the shared workflow of a site, which
    # reports under this name. No queue until their workflows run on
    # `merge_group` (same work record as the publisher's).
    cocreiamo-www-main = {
      repository    = "cocreiamo-www"
      name          = "main"
      branches      = ["~DEFAULT_BRANCH"]
      merge_methods = ["squash"]
      checks        = ["check / check", "site / site"]
      up_to_date    = false
      queue         = false
    }
    iambilotta-www-main = {
      repository    = "iambilotta-www"
      name          = "main"
      branches      = ["~DEFAULT_BRANCH"]
      merge_methods = ["squash"]
      checks        = ["check / check", "site / site"]
      up_to_date    = false
      queue         = false
    }
    # The private monorepo: a pull request and the review of its threads. Its
    # history is already in, so the rule is enforced at once. It has no
    # workflow yet, so no check is required, and the platform's queue is not
    # available to a private repository on the Team plan (decision of
    # 2026-12-03; Trunk.io is on the list of allowed providers for it).
    cocreiamo-private-main = {
      repository    = "cocreiamo-private"
      name          = "main"
      branches      = ["~DEFAULT_BRANCH"]
      merge_methods = ["squash"]
      checks        = []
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

# A repository whose workflows may write what is released has one branch: a
# workflow run on a branch runs that branch's own file, with the right the
# repository has. No branch but the default one can be created, and nobody
# bypasses this (record `work/2026-11-29-publication-to-the-products-container-packages-only-from.md`).
resource "github_repository_ruleset" "single_branch" {
  for_each = toset(["publish"])

  repository  = each.key
  name        = "single-branch"
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~ALL"]
      exclude = ["~DEFAULT_BRANCH"]
    }
  }

  rules {
    creation = true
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
  for_each = toset(["infrastructure", "anima", "architecture", ".github", "cocreiamo", "cocreiamo-private"])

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

# The rule of the product's promoted branch is configured by hand
# (configured-by-hand.yaml, GAP-009). This lets go of it without touching it.
removed {
  from = github_repository_ruleset.promoted

  lifecycle {
    destroy = false
  }
}
