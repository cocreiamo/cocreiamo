# What the cells took over (ADR-0023). Each block makes this state forget an
# object the cell of its tenant now holds; none destroys what it forgets,
# except the token each site published with, which the cell replaces with one
# of its own: that deletion is a destroy the founder approves for its plan.

removed {
  from = cloudflare_r2_bucket.site
  lifecycle {
    destroy = false
  }
}

removed {
  from = cloudflare_account_token.publish
  lifecycle {
    destroy = true
  }
}

removed {
  from = github_actions_variable.bucket
  lifecycle {
    destroy = false
  }
}

removed {
  from = github_actions_secret.account
  lifecycle {
    destroy = false
  }
}

removed {
  from = github_actions_secret.access_key
  lifecycle {
    destroy = false
  }
}

removed {
  from = github_actions_secret.secret_key
  lifecycle {
    destroy = false
  }
}

removed {
  from = github_repository_environment.site
  lifecycle {
    destroy = false
  }
}

removed {
  from = github_repository_environment_deployment_policy.site_from_main
  lifecycle {
    destroy = false
  }
}

removed {
  from = github_actions_environment_variable.bucket
  lifecycle {
    destroy = false
  }
}

removed {
  from = github_actions_environment_secret.site
  lifecycle {
    destroy = false
  }
}

removed {
  from = cloudflare_workers_custom_domain.site
  lifecycle {
    destroy = false
  }
}

removed {
  from = cloudflare_workers_kv.site
  lifecycle {
    destroy = false
  }
}
