# The repositories this code creates. Those that existed before the code
# (the others of the organization) are adopted as found and configured by hand
# (GAP-007); a repository born from now on is created here, with one entry.
#
# Created empty (no initial commit): the history of what moves into it is
# pushed as it is, with nothing to merge it onto. The rule of its main branch
# waits for that history (`history_pending_repositories` in rules.tf).
#
# How it merges pull requests is not set here: the provider would send it at
# every change, and the identity that plans cannot read it (ADR-0019, GAP-007).
# The apply sets it from repositories.json right after, and a change made by
# hand shows as drift there.

locals {
  created_repositories = {
    cocreiamo = {
      description = "The organization's monorepo"
      visibility  = "public"
    }
    # The private monorepo, created by command line on 2026-12-03 and imported
    # with its history before the code described it: the code adopts it.
    cocreiamo-private = {
      description = "The organization's private monorepo"
      visibility  = "private"
    }
    # Created by command line on 2026-12-12 (founder: create from the command
    # line, then import into the code), private, with their first content:
    # the code adopts them. The names are brands and may be public; the
    # content is not.
    knowledge = {
      description = "Knowledge base of Cocreiamo: architecture, decisions, memory, archive"
      visibility  = "private"
    }
    rogita = {
      description = "Rogita, parked as it was on 2026-12-12"
      visibility  = "private"
    }
  }
}

# The repositories knowledge and rogita were created by command line on
# 2026-12-12, private, issues and wiki off, and are adopted the same way.
# The repositories cocreiamo and cocreiamo-private were created by hand on
# 2026-12-03 (the platform lets only a person create one, GAP-007), empty, before the code described it: the
# code adopts it. A repository created later by the code needs no import.
# Once it is in the state the block does nothing; it can then be removed. The
# tests of the unit set the list empty: a simulated provider cannot import.
import {
  for_each = var.adopted_repositories
  to       = github_repository.created[each.key]
  id       = each.key
}

# Public unless an entry says private: the organization works in the open
# (founder decision 64); what is private is private on purpose.
# trivy:ignore:GIT-0001
resource "github_repository" "created" {
  for_each = local.created_repositories

  name        = each.key
  description = each.value.description
  visibility  = each.value.visibility

  # No licence file, no template, no initial commit: the content sets the
  # licence. Issues are off (decision of 2026-12-03): work is recorded as files.
  auto_init            = false
  has_issues           = false
  has_wiki             = false
  has_projects         = false
  has_discussions      = false
  has_downloads        = false
  vulnerability_alerts = true
  archive_on_destroy   = true
  # The organization refuses forks of a private repository: an update asking one fails.
  allow_forking               = each.value.visibility == "public"
  web_commit_signoff_required = false

  lifecycle {
    # A repository is never deleted by a plan: deleting one is a person's act.
    prevent_destroy = true
    ignore_changes = [
      allow_auto_merge,
      allow_merge_commit,
      allow_rebase_merge,
      allow_squash_merge,
      allow_update_branch,
      delete_branch_on_merge,
      merge_commit_message,
      merge_commit_title,
      squash_merge_commit_message,
      squash_merge_commit_title,
      auto_init,
    ]
  }
}

# Private vulnerability reporting, where SECURITY.md sends reporters. The
# platform offers it to public repositories only; the private monorepo is
# reported through the public one.
resource "restapi_object" "private_vulnerability_reporting" {
  for_each = {
    for name, repository in local.created_repositories : name => repository
    if repository.visibility == "public" && var.private_vulnerability_reporting
  }

  path           = "/repos/${local.organization}/${each.key}/private-vulnerability-reporting"
  create_path    = "/repos/${local.organization}/${each.key}/private-vulnerability-reporting"
  read_path      = "/repos/${local.organization}/${each.key}/private-vulnerability-reporting"
  update_path    = "/repos/${local.organization}/${each.key}/private-vulnerability-reporting"
  destroy_path   = "/repos/${local.organization}/${each.key}/private-vulnerability-reporting"
  create_method  = "PUT"
  update_method  = "PUT"
  destroy_method = "DELETE"
  object_id      = each.key
  data           = jsonencode({ enabled = true })

  depends_on = [github_repository.created]
}
