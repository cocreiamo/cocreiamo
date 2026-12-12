# The storage of the nightly backups, on R2. Each workflow writes to a bucket
# of its own with a token that can write the objects of that bucket and
# nothing else: the private repository's token cannot read the
# organization's backups, nor the reverse.

locals {
  item_write = "Workers R2 Storage Bucket Item Write"
  item_read  = "Workers R2 Storage Bucket Item Read"

  # Which repository and Environment writes which bucket.
  # (infrastructure/names/names.cue, generated into names.generated.json)
  names   = jsondecode(file("${path.module}/names.generated.json"))
  targets = local.names.targets

  permission      = one([for group in data.cloudflare_account_api_token_permission_groups_list.item_write.result : group.id if group.name == local.item_write])
  read_permission = one([for group in data.cloudflare_account_api_token_permission_groups_list.item_read.result : group.id if group.name == local.item_read])

  # The identifier of the App cocreiamo-backup, which reads every repository
  # and writes none; its key is set in the Environment by the founder
  # (configured-by-hand.yaml), since no person can encrypt for the pipeline.
  app_client_id = local.names.app_client_id

  # The public part of the age identity that encrypts every backup before it
  # leaves the runner; the private part is the founder's alone, in Secret
  # Manager and offline (configured-by-hand.yaml).
  age_recipient = "age15u8c9zvwcml3pldg6zl938gjgqfle98cnf97zuamykcfj7eqgewsu5jmrh"
}

data "cloudflare_account_api_token_permission_groups_list" "item_write" {
  provider = cloudflare.tokens

  account_id = local.account_id
  name       = urlencode(local.item_write)
}

resource "cloudflare_r2_bucket" "backup" {
  for_each = local.targets

  account_id = local.account_id
  name       = var.buckets[each.key]
  location   = "weur"
}

# A backup is removed by age: the storage does not know when a file was last
# read.
resource "cloudflare_r2_bucket_lifecycle" "backup" {
  for_each = local.targets

  account_id  = local.account_id
  bucket_name = cloudflare_r2_bucket.backup[each.key].name

  # Each rule states both what it removes and when an upload in parts that
  # was never completed is abandoned: the platform returns both for every
  # rule, and one left out shows as a change at every plan.
  rules = [{
    id         = "remove after ${var.days} days"
    enabled    = true
    conditions = { prefix = "" }
    delete_objects_transition = {
      condition = { type = "Age", max_age = var.days * 86400 }
    }
    abort_multipart_uploads_transition = {
      condition = { type = "Age", max_age = 86400 }
    }
  }]
}

# The token of a workflow: the objects of its bucket, and nothing else. The
# storage interface takes its identifier as the key and a digest of its value
# as the secret.
resource "cloudflare_account_token" "backup" {
  provider = cloudflare.tokens
  for_each = local.targets

  account_id = local.account_id
  name       = "writes the nightly backup of ${each.key}"

  policies = [{
    effect            = "allow"
    permission_groups = [{ id = local.permission }]
    resources = jsonencode({
      "com.cloudflare.edge.r2.bucket.${local.account_id}_default_${cloudflare_r2_bucket.backup[each.key].name}" = "*"
    })
  }]
}

locals {
  secrets = {
    for key in keys(local.targets) : key => {
      R2_ACCOUNT_ID        = local.account_id
      R2_ACCESS_KEY_ID     = cloudflare_account_token.backup[key].id
      R2_SECRET_ACCESS_KEY = sha256(cloudflare_account_token.backup[key].value)
    }
  }
  secret_names = toset(["R2_ACCOUNT_ID", "R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY"])
  secret_pairs = {
    for pair in setproduct(keys(local.targets), local.secret_names) :
    "${pair[0]}/${pair[1]}" => { target = pair[0], name = pair[1] }
  }
}

# Only the default branch enters an Environment: a workflow run on any ref
# runs that ref's own file and a condition written in it cannot keep a
# credential from a branch.
resource "github_repository_environment" "backup" {
  for_each = local.targets

  repository  = each.value.repository
  environment = each.value.environment

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "main" {
  for_each = local.targets

  repository     = each.value.repository
  environment    = github_repository_environment.backup[each.key].environment
  branch_pattern = "main"

  lifecycle {
    postcondition {
      condition     = self.branch_pattern == "main"
      error_message = "The deployment policy of a backup Environment is the main branch alone."
    }
  }
}

resource "github_actions_environment_secret" "backup" {
  for_each = local.secret_pairs

  repository  = local.targets[each.value.target].repository
  environment = github_repository_environment.backup[each.value.target].environment
  secret_name = each.value.name
  value       = local.secrets[each.value.target][each.value.name]

  lifecycle {
    precondition {
      condition = (
        github_repository_environment_deployment_policy.main[each.value.target].branch_pattern == "main" &&
        github_repository_environment.backup[each.value.target].deployment_branch_policy[0].custom_branch_policies &&
        !github_repository_environment.backup[each.value.target].deployment_branch_policy[0].protected_branches
      )
      error_message = "A credential goes into an Environment only when its deployment policy admits the main branch alone."
    }
  }
}

resource "github_actions_environment_variable" "bucket" {
  for_each = local.targets

  repository    = each.value.repository
  environment   = github_repository_environment.backup[each.key].environment
  variable_name = "R2_BUCKET"
  value         = cloudflare_r2_bucket.backup[each.key].name
}

# A repository variable, not an Environment's: the client sites are dumped in
# the jobs of their own deploy Environments, and a public key gives nothing to
# a branch that reads it.
resource "github_actions_variable" "age_recipient" {
  for_each = local.targets

  repository    = each.value.repository
  variable_name = "BACKUP_AGE_RECIPIENT"
  value         = local.age_recipient
}

resource "github_actions_environment_variable" "app" {
  repository    = local.targets.github.repository
  environment   = github_repository_environment.backup["github"].environment
  variable_name = "BACKUP_APP_CLIENT_ID"
  value         = local.app_client_id
}

check "backup_environments_admit_main_only" {
  assert {
    condition = alltrue([
      for key in keys(local.targets) :
      github_repository_environment_deployment_policy.main[key].branch_pattern == "main" &&
      github_repository_environment.backup[key].deployment_branch_policy[0].custom_branch_policies
    ])
    error_message = "An Environment of a backup admits more than the main branch."
  }
}
