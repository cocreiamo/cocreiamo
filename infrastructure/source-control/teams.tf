# The team that owns what only the founder may change (founder's decision of
# 2026-12-03): CODEOWNERS names `@cocreiamo/founder`, not a person's account.
# Continuity is changing who is in the team, and a team takes no seat. Its
# members are not listed in a CODEOWNERS file, so the founder's account is
# written only in the input of this unit (ADR-0008).
resource "github_team" "founder" {
  name        = "founder"
  description = "The founder: owner of the paths that govern the organization (CODEOWNERS)."
  privacy     = "closed"
}

resource "github_team_membership" "founder" {
  team_id  = github_team.founder.id
  username = var.owner_username
  role     = "maintainer"
}

# The platform recognises a team in CODEOWNERS only if it can write to the
# repository. Every repository that has a rule on its main branch.
resource "github_team_repository" "founder" {
  for_each = toset([for rule in local.rules : rule.repository])

  team_id    = github_team.founder.id
  repository = try(github_repository.created[each.key].name, each.key)
  permission = "push"
}

# The founder team's access to the repository archived on 2026-12-05, held
# apart for one apply like its rule (rules.tf).
resource "github_team_repository" "archived" {
  for_each = toset([for rule in local.archived_rules : rule.repository])

  team_id    = github_team.founder.id
  repository = try(github_repository.created[each.key].name, each.key)
  permission = "push"
}

moved {
  from = github_team_repository.founder["iambilotta-www"]
  to   = github_team_repository.archived["iambilotta-www"]
}
