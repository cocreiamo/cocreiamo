# How the repositories of the organization merge pull requests, from one file
# (repositories.json, ADR-0019). Only the settings of the file are declared:
# everything else of a repository is left as the platform has it. The platform
# shows these settings only to a caller that can write them (GAP-007), so they
# are set here, by the founder's own sign-in, and never by a plan of the
# pipeline. A change made by hand shows as a difference at the next run.
#
# The repository the code creates (source-control) is adopted here by its
# merge settings only; source-control ignores them.

# The private monorepo is declared renamed to `platform` (repositories.json, key `platform`): its
# settings keep their place in the state. It is renamed by the source-control unit; this one sets the
# same name, so neither renames it back.
moved {
  from = github_repository.merge_settings["cocreiamo-private"]
  to   = github_repository.merge_settings["platform"]
}

# trivy:ignore:GIT-0001
resource "github_repository" "merge_settings" {
  for_each = var.merge_settings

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
    # What repositories.json does not declare stays as the platform has it;
    # left unset, the provider would clear it.
    ignore_changes = [description, homepage_url, topics, has_projects, has_wiki, has_discussions]
  }
}
