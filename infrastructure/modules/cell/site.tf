# One bucket for each site, and one token that reads and writes that bucket
# alone: the repository of a site can publish and roll back its own site
# and cannot touch another (the decision is ADR 0001 of the repository
# `sites`).

locals {
  # The names of the three secrets a site publishes with, from facts.secretSets.sitePublish
  # (infrastructure/names/names.cue, generated into names.generated.json).
  publish = jsondecode(file("${path.module}/names.generated.json")).site_publish

  # The name of the permission as the platform lists it.
  bucket_items_permission = "Workers R2 Storage Bucket Item Write"
  bucket_items            = one([for group in data.cloudflare_account_api_token_permission_groups_list.bucket_items.result : group.id if group.name == local.bucket_items_permission])

  # The zone each site is served from: the zone it is named for, or the one
  # it lies under.
  site_zones = {
    for key, site in var.sites : key => one([for zone_key, zone in var.zones : zone_key if site.hostname == zone.name || endswith(site.hostname, ".${zone.name}")])
  }
}

data "cloudflare_account_api_token_permission_groups_list" "bucket_items" {
  provider = cloudflare.tokens

  account_id = module.contract.account_id
  name       = urlencode(local.bucket_items_permission)
}

resource "cloudflare_r2_bucket" "site" {
  for_each = var.sites

  account_id = module.contract.account_id
  name       = each.value.bucket
  location   = "weur"
}

resource "cloudflare_account_token" "publish" {
  provider = cloudflare.tokens
  for_each = var.sites

  account_id = module.contract.account_id
  name       = "publishes the site ${each.key}"

  policies = [{
    effect            = "allow"
    permission_groups = [{ id = local.bucket_items }]
    resources = jsonencode({
      "com.cloudflare.edge.r2.bucket.${module.contract.account_id}_default_${cloudflare_r2_bucket.site[each.key].name}" = "*"
    })
  }]
}

# What the action that publishes reads in the repository of the site. The
# storage interface takes the identifier of the token as the key and a
# digest of its value as the secret.
locals {
  secrets = {
    for key, site in var.sites : key => {
      (local.publish.account)    = module.contract.account_id
      (local.publish.access_key) = cloudflare_account_token.publish[key].id
      (local.publish.secret_key) = sha256(cloudflare_account_token.publish[key].value)
    }
  }
  secret_names = toset(values(local.publish))

  in_repository  = { for key, site in var.sites : key => site if site.environment == null }
  in_environment = { for key, site in var.sites : key => site if site.environment != null }
}

resource "github_actions_variable" "bucket" {
  for_each = local.in_repository

  repository    = each.value.repository
  variable_name = "SITE_BUCKET"
  value         = cloudflare_r2_bucket.site[each.key].name
}

resource "github_actions_secret" "account" {
  for_each = local.in_repository

  repository  = each.value.repository
  secret_name = local.publish.account
  value       = local.secrets[each.key][local.publish.account]
}

resource "github_actions_secret" "access_key" {
  for_each = local.in_repository

  repository  = each.value.repository
  secret_name = local.publish.access_key
  value       = local.secrets[each.key][local.publish.access_key]
}

resource "github_actions_secret" "secret_key" {
  for_each = local.in_repository

  repository  = each.value.repository
  secret_name = local.publish.secret_key
  value       = local.secrets[each.key][local.publish.secret_key]
}

# The same, for a site that keeps its token in an Environment: a job enters
# it only from the default branch, so a workflow of a branch cannot publish
# (a condition written in a workflow could be edited by that branch).
resource "github_repository_environment" "site" {
  for_each = local.in_environment

  repository  = each.value.repository
  environment = each.value.environment

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "site_from_main" {
  for_each = local.in_environment

  repository     = each.value.repository
  environment    = github_repository_environment.site[each.key].environment
  branch_pattern = "main"

  lifecycle {
    postcondition {
      condition     = self.branch_pattern == "main"
      error_message = "The deployment policy of the Environment of a site is the main branch alone."
    }
  }
}

resource "github_actions_environment_variable" "bucket" {
  for_each = local.in_environment

  repository    = each.value.repository
  environment   = github_repository_environment.site[each.key].environment
  variable_name = "SITE_BUCKET"
  value         = cloudflare_r2_bucket.site[each.key].name
}

resource "github_actions_environment_secret" "site" {
  for_each = { for pair in setproduct(keys(local.in_environment), local.secret_names) : "${pair[0]}/${pair[1]}" => { site = pair[0], name = pair[1] } }

  repository  = var.sites[each.value.site].repository
  environment = github_repository_environment.site[each.value.site].environment
  secret_name = each.value.name
  value       = local.secrets[each.value.site][each.value.name]

  lifecycle {
    precondition {
      condition = (
        github_repository_environment_deployment_policy.site_from_main[each.value.site].branch_pattern == "main" &&
        github_repository_environment.site[each.value.site].deployment_branch_policy[0].custom_branch_policies &&
        !github_repository_environment.site[each.value.site].deployment_branch_policy[0].protected_branches
      )
      error_message = "A credential goes into an Environment only when its deployment policy admits the main branch alone."
    }
  }
}

# The boundary between this cell and the repository of a site: the token that
# publishes sits in an Environment that only the default branch enters. A
# check reports it at every plan, whatever the secrets do.
check "site_environments_admit_main_only" {
  assert {
    condition = alltrue([
      for key, environment in github_repository_environment.site :
      github_repository_environment_deployment_policy.site_from_main[key].branch_pattern == "main" &&
      environment.deployment_branch_policy[0].custom_branch_policies
    ])
    error_message = "The Environment of a site admits more than the main branch."
  }
}

# The name a site answers at is attached to the Worker of the sites here, by
# the token that applies: the token of the repository of the Worker was
# refused it.
# The platform makes the record and the certificate of the name itself.
resource "cloudflare_workers_custom_domain" "site" {
  for_each = var.sites

  account_id = module.contract.account_id
  zone_id    = cloudflare_zone.this[local.site_zones[each.key]].id
  hostname   = each.value.hostname
  service    = module.contract.sites_worker
}

# The entry of the site in the one list of the sites, which the Workers read:
# its name, its repository, the binding of its bucket and whether it has a
# status page. The list itself (the namespace) is the platform's.
resource "cloudflare_workers_kv" "site" {
  for_each = var.sites

  account_id   = module.contract.account_id
  namespace_id = module.contract.registry_namespace_id
  key_name     = each.value.hostname
  value = jsonencode({
    repository = "cocreiamo/${each.value.repository}"
    bucket     = each.value.bucket
    binding    = upper(replace(each.value.bucket, "-", "_"))
    status     = each.value.status
  })
  # The same, returned with the names when the list is read whole, so that
  # a Worker reads every site with one call per thousand.
  metadata = jsonencode({
    repository = "cocreiamo/${each.value.repository}"
    binding    = upper(replace(each.value.bucket, "-", "_"))
    status     = each.value.status
  })
}
