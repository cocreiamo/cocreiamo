// What the daily reverse check compares (requirement everyResourceThatExistsIsHeldOrDeclared): every
// resource the inventory of a platform lists must be held by the state of a unit, declared in
// configured-by-hand.yaml, or be of a kind declared here as the platform's own. The command is
// infrastructure/tools/src/pipeline/reality.ts; it reads the typed copy generated from this file.
package names

#Platform: "google" | "cloudflare" | "github"

// How a resource of the code is named in the inventory of its platform. In `name`, `{attribute}` is the
// value of that attribute in the state. On Google Cloud the name is the full resource name of Cloud
// Asset Inventory, and a project written by its id or by its number is the same project.
#Named: {
	platform: #Platform
	kind:     string
	name:     string
}

// A kind, or a name of a kind, that the platform makes by itself and nobody asked for: never reported.
#PlatformOwn: {
	platform: #Platform
	kind:     string
	// A regular expression on the name; absent, every resource of the kind.
	name?: string
	why:   string
}

reality: {
	named: [string]: #Named
	named: {
		google_project:                             {platform: "google", kind: "cloudresourcemanager.googleapis.com/Project", name: "//cloudresourcemanager.googleapis.com/projects/{project_id}"}
		google_folder:                              {platform: "google", kind: "cloudresourcemanager.googleapis.com/Folder", name: "//cloudresourcemanager.googleapis.com/{name}"}
		google_resource_manager_lien:               {platform: "google", kind: "cloudresourcemanager.googleapis.com/Lien", name: "//cloudresourcemanager.googleapis.com/liens/{name}"}
		google_tags_tag_key:                        {platform: "google", kind: "cloudresourcemanager.googleapis.com/TagKey", name: "//cloudresourcemanager.googleapis.com/{name}"}
		google_tags_tag_value:                      {platform: "google", kind: "cloudresourcemanager.googleapis.com/TagValue", name: "//cloudresourcemanager.googleapis.com/{name}"}
		google_project_service:                     {platform: "google", kind: "serviceusage.googleapis.com/Service", name: "//serviceusage.googleapis.com/projects/{project}/services/{service}"}
		google_essential_contacts_contact:          {platform: "google", kind: "essentialcontacts.googleapis.com/Contact", name: "//essentialcontacts.googleapis.com/{name}"}
		google_iam_deny_policy:                     {platform: "google", kind: "iam.googleapis.com/PolicyV2", name: "//iam.googleapis.com/policies/{parent}/denypolicies/{name}"}
		google_service_account:                     {platform: "google", kind: "iam.googleapis.com/ServiceAccount", name: "//iam.googleapis.com/projects/{project}/serviceAccounts/{email}"}
		google_iam_workload_identity_pool:          {platform: "google", kind: "iam.googleapis.com/WorkloadIdentityPool", name: "//iam.googleapis.com/{name}"}
		google_iam_workload_identity_pool_provider: {platform: "google", kind: "iam.googleapis.com/WorkloadIdentityPoolProvider", name: "//iam.googleapis.com/{name}"}
		google_kms_key_ring:                        {platform: "google", kind: "cloudkms.googleapis.com/KeyRing", name: "//cloudkms.googleapis.com/{id}"}
		google_kms_crypto_key:                      {platform: "google", kind: "cloudkms.googleapis.com/CryptoKey", name: "//cloudkms.googleapis.com/{id}"}
		google_storage_bucket:                      {platform: "google", kind: "storage.googleapis.com/Bucket", name: "//storage.googleapis.com/{name}"}
		google_logging_project_bucket_config:       {platform: "google", kind: "logging.googleapis.com/LogBucket", name: "//logging.googleapis.com/{id}"}
		google_logging_project_sink:                {platform: "google", kind: "logging.googleapis.com/LogSink", name: "//logging.googleapis.com/{id}"}
		google_monitoring_notification_channel:     {platform: "google", kind: "monitoring.googleapis.com/NotificationChannel", name: "//monitoring.googleapis.com/{name}"}
		google_cloud_run_v2_service:                {platform: "google", kind: "run.googleapis.com/Service", name: "//run.googleapis.com/projects/{project}/locations/{location}/services/{name}"}
		google_cloud_run_domain_mapping:            {platform: "google", kind: "run.googleapis.com/DomainMapping", name: "//run.googleapis.com/projects/{project}/locations/{location}/domainmappings/{name}"}
		google_secret_manager_secret:               {platform: "google", kind: "secretmanager.googleapis.com/Secret", name: "//secretmanager.googleapis.com/{name}"}

		cloudflare_zone:                 {platform: "cloudflare", kind: "zone", name: "{id}"}
		cloudflare_dns_record:           {platform: "cloudflare", kind: "dns_record", name: "{id}"}
		cloudflare_r2_bucket:            {platform: "cloudflare", kind: "r2_bucket", name: "{name}"}
		cloudflare_workers_script:       {platform: "cloudflare", kind: "workers_script", name: "{script_name}"}
		cloudflare_workers_kv_namespace: {platform: "cloudflare", kind: "kv_namespace", name: "{id}"}

		github_repository:             {platform: "github", kind: "repository", name: "{name}"}
		github_repository_environment: {platform: "github", kind: "environment", name: "{repository}:{environment}"}
	}

	// The kinds each platform's inventory is read for. Google Cloud is read whole, through Cloud Asset
	// Inventory over the organization; on Cloudflare and GitHub each kind is one list call, and a kind
	// not here is not compared yet (work/2026-12-10-reverse-drift-covers-every-kind-of-cloudflare-and-github.md).
	listed: {
		cloudflare: ["zone", "dns_record", "r2_bucket", "workers_script", "kv_namespace"]
		github:     ["repository", "environment"]
	}

	// A resource of these kinds is held when the resource it belongs to is held: it is made by the platform
	// as part of its parent (a revision for each change of a service, a version for each key or secret).
	followsParent: [
		"run.googleapis.com/Revision",
		"cloudkms.googleapis.com/CryptoKeyVersion",
		"secretmanager.googleapis.com/SecretVersion",
		"cloudbilling.googleapis.com/ProjectBillingInfo",
	]

	platformOwn: [...#PlatformOwn]
	platformOwn: [
		{platform: "google", kind: "logging.googleapis.com/LogBucket", name: "/buckets/_(Default|Required)$", why: "Cloud Logging makes the buckets _Default and _Required in every project; _Required cannot be changed or removed"},
		{platform: "google", kind: "logging.googleapis.com/LogSink", name: "/sinks/_(Default|Required)$", why: "Cloud Logging makes the sinks _Default and _Required in every project"},
		{platform: "google", kind: "iam.googleapis.com/ServiceAccount", name: "/serviceAccounts/[0-9]+-compute@developer\\.gserviceaccount\\.com$", why: "Google makes the default compute service account when Compute Engine or Cloud Run is turned on; the code names it where a service runs as it"},
		for service in _onByDefault {
			platform: "google"
			kind:     "serviceusage.googleapis.com/Service"
			name:     "/services/\(service)$"
			why:      "turned on by Google in every project created from the console or gcloud (https://docs.cloud.google.com/service-usage/docs/enabled-service, read 2026-12-10)"
		},
	]
}

// https://docs.cloud.google.com/service-usage/docs/enabled-service, read 2026-12-10.
_onByDefault: [
	"apptopology.googleapis.com",
	"analyticshub.googleapis.com",
	"bigquery.googleapis.com",
	"bigqueryconnection.googleapis.com",
	"bigquerydatapolicy.googleapis.com",
	"bigquerydatatransfer.googleapis.com",
	"bigquerymigration.googleapis.com",
	"bigqueryreservation.googleapis.com",
	"bigquerystorage.googleapis.com",
	"dataform.googleapis.com",
	"dataplex.googleapis.com",
	"datastore.googleapis.com",
	"logging.googleapis.com",
	"monitoring.googleapis.com",
	"sql-component.googleapis.com",
	"storage-component.googleapis.com",
	"storage.googleapis.com",
	"cloudtrace.googleapis.com",
	"cloudapis.googleapis.com",
	"storage-api.googleapis.com",
	"servicemanagement.googleapis.com",
	"serviceusage.googleapis.com",
	"telemetry.googleapis.com",
]
