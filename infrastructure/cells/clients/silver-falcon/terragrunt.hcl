# One tenant's presence on the platforms, in one state (ADR-0022). Every cell
# has this file, byte for byte; what differs is its inputs. What the code
# describes is in modules/cell, which reads the platform only through the
# contract.

include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_parent_terragrunt_dir()}/modules//cell"
}

# The tenant's names and identifiers, which are not public (ADR-0008).
inputs = merge(
  yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/inputs.enc.yaml")),
  {
    # Present only when the pipeline applies: a plan reads tokens with the
    # token that reads (docs/runbooks/secrets.md).
    token_that_changes_tokens = get_env("CLOUDFLARE_BOOTSTRAP_TOKEN", "")
  }
)

# What is adopted, declared as code and applied by the pipeline (R23). An
# object that is in the state of a unit of a layer is imported here and
# forgotten there, so the plan of a move is made of imports and changes
# nothing on a platform.
#
# GAP-006: these declarations are generated here, and not written next to the
# resources, because the tests of the module crash on an import block.
#
# What the code creates and has no identifier for (the token of a site) is not
# imported: the cell makes a new one.
generate "imports" {
  path      = "imports.tf"
  if_exists = "overwrite"
  contents  = <<-IMPORTS
    import {
      for_each = var.zones
      to       = cloudflare_zone.this[each.key]
      id       = each.value.id
    }

    import {
      for_each = var.zones
      to       = cloudflare_zone_dnssec.this[each.key]
      id       = each.value.id
    }

    import {
      for_each = { for key, zone in var.zones : key => zone if zone.hsts != null }
      to       = cloudflare_zone_setting.hsts[each.key]
      id       = "$${each.value.id}/security_header"
    }

    import {
      for_each = { for key, record in var.records : key => record if record.id != null }
      to       = cloudflare_dns_record.this[each.key]
      id       = "$${var.zones[each.value.zone].id}/$${each.value.id}"
    }

    import {
      for_each = var.redirects
      to       = cloudflare_ruleset.redirects[each.key]
      id       = "zones/$${var.zones[each.key].id}/$${each.value.id}"
    }

    import {
      for_each = var.catch_all
      to       = cloudflare_email_routing_catch_all.this[each.key]
      id       = var.zones[each.key].id
    }

    import {
      for_each = var.sending
      to       = mailtrap_domain.sending[each.key]
      id       = each.value.id
    }

    import {
      for_each = local.company_sending
      to       = aws_sesv2_email_identity.company[each.key]
      id       = var.zones[each.value.zone].name
    }

    import {
      for_each = local.company_sending
      to       = aws_sesv2_email_identity_mail_from_attributes.company[each.key]
      id       = var.zones[each.value.zone].name
    }

    import {
      for_each = var.sites
      to       = cloudflare_r2_bucket.site[each.key]
      id       = "$${module.contract.account_id}/$${each.value.bucket}/default"
    }

    import {
      for_each = local.in_repository
      to       = github_actions_variable.bucket[each.key]
      id       = "$${each.value.repository}:SITE_BUCKET"
    }

    import {
      for_each = local.in_repository
      to       = github_actions_secret.account[each.key]
      id       = "$${each.value.repository}/R2_ACCOUNT_ID"
    }

    import {
      for_each = local.in_repository
      to       = github_actions_secret.access_key[each.key]
      id       = "$${each.value.repository}/R2_ACCESS_KEY_ID"
    }

    import {
      for_each = local.in_repository
      to       = github_actions_secret.secret_key[each.key]
      id       = "$${each.value.repository}/R2_SECRET_ACCESS_KEY"
    }

    import {
      for_each = local.in_environment
      to       = github_repository_environment.site[each.key]
      id       = "$${each.value.repository}:$${each.value.environment}"
    }

    import {
      for_each = { for key, site in local.in_environment : key => site if site.deployment_policy_id != null }
      to       = github_repository_environment_deployment_policy.site_from_main[each.key]
      id       = "$${each.value.repository}:$${each.value.environment}:$${each.value.deployment_policy_id}"
    }

    import {
      for_each = local.in_environment
      to       = github_actions_environment_variable.bucket[each.key]
      id       = "$${each.value.repository}:$${each.value.environment}:SITE_BUCKET"
    }

    import {
      for_each = { for pair in setproduct(keys(local.in_environment), local.secret_names) : "$${pair[0]}/$${pair[1]}" => { site = pair[0], name = pair[1] } }
      to       = github_actions_environment_secret.site[each.key]
      id       = "$${var.sites[each.value.site].repository}:$${var.sites[each.value.site].environment}:$${each.value.name}"
    }

    import {
      for_each = { for key, site in var.sites : key => site if site.custom_domain_id != null }
      to       = cloudflare_workers_custom_domain.site[each.key]
      id       = "$${module.contract.account_id}/$${each.value.custom_domain_id}"
    }

    import {
      for_each = { for key, site in var.sites : key => site if site.status && site.status_domain_id != null }
      to       = cloudflare_workers_custom_domain.page[each.key]
      id       = "$${module.contract.account_id}/$${each.value.status_domain_id}"
    }

    import {
      for_each = var.sites
      to       = cloudflare_workers_kv.site[each.key]
      id       = "$${module.contract.account_id}/$${module.contract.registry_namespace_id}/$${each.value.hostname}"
    }

    import {
      for_each = local.project
      to       = google_project.this[each.key]
      id       = each.value.project_id
    }

    import {
      for_each = local.project
      to       = google_project_iam_audit_config.all[each.key]
      id       = "${each.value.project_id} allServices"
    }

    import {
      for_each = local.tagging
      to       = google_cloud_run_v2_service.tagging[each.key]
      id       = "projects/${var.project.project_id}/locations/${local.tagging_region}/services/${each.value.name}"
    }

    import {
      for_each = length(local.tagging) == 0 ? {} : { this = true }
      to       = google_project_service.run[each.key]
      id       = "${var.project.project_id}/run.googleapis.com"
    }

    import {
      for_each = length(local.tagging) == 0 ? {} : { this = var.server_side_tagging.hostname }
      to       = google_cloud_run_domain_mapping.tagging[each.key]
      id       = "locations/${local.tagging_region}/namespaces/${var.project.project_id}/domainmappings/${each.value}"
    }

    import {
      for_each = var.budget_channel == null || var.project == null ? {} : { this = var.budget_channel }
      to       = google_monitoring_notification_channel.budget[each.key]
      id       = "projects/${var.project.project_id}/notificationChannels/${each.value.id}"
    }

    import {
      for_each = var.project == null ? {} : var.interfaces_off
      to       = google_project_service.off[each.key]
      id       = "${var.project.project_id}/${each.key}"
    }
  IMPORTS
}
