// What the catalog of the organization (Backstage, `catalog/` and the `catalog-info.yaml` files) is made of
// besides what other facts already say: the domains and systems every entity belongs to, and which kind of
// entity each type of OpenTofu resource is. The entities themselves are written by `mise run generate`
// (shared/tools/src/lib/catalog.ts) from this file, from the repositories and Workers of the other facts and
// from the `resource` blocks of infrastructure/, so the catalog cannot drift from what is declared; the check
// fails on a resource type that is in neither list below, so a new kind of resource is classified on the day
// it is declared.
package facts

#Domain: {
	description: string & !=""
}

#System: {
	description: string & !=""
	domain:      string & !=""
}

// The team that owns the entities that are generated: a team of the organization, as the GitHub provider of
// Backstage names it (CODEOWNERS names the same team).
#Owner: =~"^[a-z][a-z0-9-]*$"

// How an OpenTofu resource type appears in the catalog: a `Resource` of this type, in this system.
#CataloguedType: {
	type:        string & !=""
	system:      string & !=""
	description: string & !=""
}

catalog: {
	owner: #Owner & "founder"

	domains: [=~"^[a-z][a-z0-9-]*$"]: #Domain
	domains: {
		platform: description: "What the organization runs for itself and for its tenants: the factory, the infrastructure, the Workers and the public site."
		product: description:  "The product the organization sells, built on the platform."
	}

	systems: [=~"^[a-z][a-z0-9-]*$"]: #System
	systems: {
		factory: {
			domain:      "platform"
			description: "The standards, skills, checks and generators every folder obeys, and the architecture records that decide them."
		}
		infrastructure: {
			domain:      "platform"
			description: "The platform as code: the organization, the repositories, the zones, the storage, the databases and the pipeline that applies them."
		}
		services: {
			domain:      "platform"
			description: "The Workers the platform runs (the build cache, the sites and the status) and the release of images."
		}
		"public-site": {
			domain:      "platform"
			description: "The public site of the organization and the way sites are published."
		}
		anima: {
			domain:      "product"
			description: "The product: requirements first, no code yet."
		}
	}

	// A type that becomes a `Resource` of the catalog, one for each `resource` block of it.
	resourceTypes: [=~"^[a-z][a-z0-9_]*$"]: #CataloguedType
	resourceTypes: {
		cloudflare_zone: {
			type:        "dns-zone"
			system:      "infrastructure"
			description: "A DNS zone on Cloudflare"
		}
		cloudflare_workers_custom_domain: {
			type:        "hostname"
			system:      "infrastructure"
			description: "A hostname a Worker answers at"
		}
		cloudflare_r2_custom_domain: {
			type:        "hostname"
			system:      "infrastructure"
			description: "A hostname in front of an R2 bucket"
		}
		cloudflare_r2_bucket: {
			type:        "object-storage-bucket"
			system:      "infrastructure"
			description: "An R2 bucket"
		}
		cloudflare_d1_database: {
			type:        "database"
			system:      "infrastructure"
			description: "A D1 database"
		}
		cloudflare_queue: {
			type:        "queue"
			system:      "infrastructure"
			description: "A Cloudflare queue"
		}
		cloudflare_workers_kv_namespace: {
			type:        "key-value-store"
			system:      "infrastructure"
			description: "A Workers KV namespace"
		}
		google_project: {
			type:        "cloud-project"
			system:      "infrastructure"
			description: "A Google Cloud project"
		}
		google_folder: {
			type:        "cloud-folder"
			system:      "infrastructure"
			description: "A Google Cloud folder"
		}
		google_storage_bucket: {
			type:        "object-storage-bucket"
			system:      "infrastructure"
			description: "A Google Cloud Storage bucket"
		}
		google_kms_key_ring: {
			type:        "key-ring"
			system:      "infrastructure"
			description: "A Cloud KMS key ring"
		}
		google_pubsub_topic: {
			type:        "topic"
			system:      "infrastructure"
			description: "A Pub/Sub topic"
		}
		google_cloud_run_v2_service: {
			type:        "service-runtime"
			system:      "infrastructure"
			description: "A Cloud Run service"
		}
		healthchecksio_check: {
			type:        "heartbeat"
			system:      "infrastructure"
			description: "A heartbeat check of Healthchecks"
		}
		github_repository: {
			type:        "git-repository"
			system:      "infrastructure"
			description: "A GitHub repository"
		}
		aws_sesv2_email_identity: {
			type:        "sending-domain"
			system:      "infrastructure"
			description: "An Amazon SES sending identity"
		}
		aws_sns_topic: {
			type:        "topic"
			system:      "infrastructure"
			description: "An Amazon SNS topic"
		}
		mailtrap_domain: {
			type:        "sending-domain"
			system:      "infrastructure"
			description: "A Mailtrap sending domain"
		}
	}

	// A type that is a setting, a binding, a rule or a secret of a resource and not a thing of its own, with the
	// reason: it is described by the resource it belongs to.
	notCatalogued: [=~"^[a-z][a-z0-9_]*$"]: string & !=""
	notCatalogued: {
		github_repository_environment:                    "an Environment is a setting of a repository"
		github_repository_environment_deployment_policy:  "a policy of an Environment"
		github_actions_environment_variable:              "a variable of an Environment"
		github_actions_environment_secret:                "a secret of an Environment, its value never in the catalog"
		github_actions_variable:                          "a variable of a repository"
		github_actions_secret:                            "a secret of a repository, its value never in the catalog"
		github_actions_organization_workflow_permissions: "a setting of the organization"
		github_actions_organization_permissions:          "a setting of the organization"
		github_organization_settings:                     "a setting of the organization"
		github_repository_ruleset:                        "a rule of a repository"
		github_team:                                      "the teams are the groups the GitHub provider of Backstage writes"
		github_team_membership:                           "membership is read by the GitHub provider of Backstage"
		github_team_repository:                           "the access of a team to a repository"
		github_membership:                                "membership is read by the GitHub provider of Backstage"
		cloudflare_account_token:                         "a token, its value never in the catalog"
		cloudflare_zone_setting:                          "a setting of a zone"
		cloudflare_zone_dnssec:                           "a setting of a zone"
		cloudflare_workers_kv:                            "a key of a namespace, which is the resource"
		cloudflare_dns_record:                            "a record of a zone"
		cloudflare_ruleset:                               "a rule of a zone"
		cloudflare_r2_bucket_lifecycle:                   "the lifecycle of a bucket"
		cloudflare_email_routing_catch_all:               "a rule of the mail routing of a zone"
		google_storage_bucket_iam_binding:                "an access binding"
		google_kms_crypto_key_iam_binding:                "an access binding"
		google_kms_crypto_key:                            "a key of a key ring: the key ring is the resource"
		google_project_service:                           "a service enabled on a project"
		google_project_iam_audit_config:                  "a setting of a project"
		google_project_iam_member:                        "an access binding"
		google_organization_iam_member:                   "an access binding"
		google_monitoring_notification_channel:           "a channel of the monitoring"
		google_essential_contacts_contact:                "a contact of the organization"
		google_tags_tag_key:                              "a tag of the organization"
		google_tags_tag_value:                            "a tag of the organization"
		google_tags_location_tag_binding:                 "a tag binding"
		google_service_account:                           "an identity of a pipeline, not a thing that is run"
		google_resource_manager_lien:                     "a protection of a project"
		google_pubsub_subscription:                       "a subscription of a topic"
		google_pubsub_subscription_iam_member:            "an access binding"
		google_org_policy_policy:                         "a policy of the organization"
		google_logging_project_sink:                      "a sink of the audit log"
		google_logging_project_bucket_config:             "the configuration of a log bucket"
		google_iam_deny_policy:                           "a policy of the organization"
		google_cloud_run_domain_mapping:                  "the hostname of a Cloud Run service"
		google_billing_budget:                            "the budget of the organization"
		aws_sns_topic_policy:                             "a policy of a topic"
		aws_sesv2_email_identity_mail_from_attributes:    "an attribute of a sending identity"
		aws_sesv2_configuration_set:                      "a setting of the sending"
		aws_sesv2_configuration_set_event_destination:    "a setting of the sending"
		aws_budgets_budget:                               "the budget of the organization"
		restapi_object:                                   "an object of an API written through a generic provider"
	}
}
