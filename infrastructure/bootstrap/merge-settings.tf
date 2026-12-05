# How the repositories of the organization merge pull requests, from one file
# (repositories.json, ADR-0019). Only the settings of the file are declared:
# everything else of a repository is left as the platform has it. The platform
# shows these settings only to a caller that can write them (GAP-007), so they
# are set here, by the founder's own sign-in, and never by a plan of the
# pipeline. A change made by hand shows as a difference at the next run.
#
# The repository the code creates (source-control) is adopted here by its
# merge settings only; source-control ignores them.

# trivy:ignore:GIT-0001
# The repositories archived on 2026-12-05 leave the code in two applies of the
# bootstrap: this one moves their instances to a resource of their own, the
# next forgets it without destroying (work item
# 2026-12-05-let-go-of-the-archived-personal-site-repository).
locals {
  archived_repositories   = ["iambilotta-www"]
  active_merge_settings   = { for name, settings in var.merge_settings : name => settings if !contains(local.archived_repositories, name) }
  archived_merge_settings = { for name, settings in var.merge_settings : name => settings if contains(local.archived_repositories, name) }
}

resource "github_repository" "merge_settings" {
  for_each = local.active_merge_settings

  name = each.key

  allow_auto_merge            = each.value.allow_auto_merge
  allow_merge_commit          = each.value.allow_merge_commit
  allow_rebase_merge          = each.value.allow_rebase_merge
  allow_squash_merge          = each.value.allow_squash_merge
  allow_update_branch         = each.value.allow_update_branch
  delete_branch_on_merge      = each.value.delete_branch_on_merge
  merge_commit_message        = each.value.merge_commit_message
  merge_commit_title          = each.value.merge_commit_title
  squash_merge_commit_message = each.value.squash_merge_commit_message
  squash_merge_commit_title   = each.value.squash_merge_commit_title
  web_commit_signoff_required = each.value.web_commit_signoff_required
  has_issues                  = each.value.has_issues

  archive_on_destroy = true

  lifecycle {
    # A repository is never deleted by a plan: deleting one is a person's act.
    prevent_destroy = true
  }
}

# trivy:ignore:GIT-0001
resource "github_repository" "archived" {
  for_each = local.archived_merge_settings

  name = each.key

  allow_auto_merge            = each.value.allow_auto_merge
  allow_merge_commit          = each.value.allow_merge_commit
  allow_rebase_merge          = each.value.allow_rebase_merge
  allow_squash_merge          = each.value.allow_squash_merge
  allow_update_branch         = each.value.allow_update_branch
  delete_branch_on_merge      = each.value.delete_branch_on_merge
  merge_commit_message        = each.value.merge_commit_message
  merge_commit_title          = each.value.merge_commit_title
  squash_merge_commit_message = each.value.squash_merge_commit_message
  squash_merge_commit_title   = each.value.squash_merge_commit_title
  web_commit_signoff_required = each.value.web_commit_signoff_required
  has_issues                  = each.value.has_issues

  archive_on_destroy = true

  lifecycle {
    # A repository is never deleted by a plan: deleting one is a person's act.
    prevent_destroy = true
  }
}

moved {
  from = github_repository.merge_settings["iambilotta-www"]
  to   = github_repository.archived["iambilotta-www"]
}
