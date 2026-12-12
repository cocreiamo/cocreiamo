<!-- Printed by `mise run inventory:show` from architecture.toml. -->

# The map of the platform

What exists and what each thing gives to another. A tenant never
appears by name. The map is refused when it leaves out a unit, a
protected repository or a credential the pipeline hands over.

```mermaid
flowchart LR
    subgraph person["People"]
        person_visitor["A visitor of a site"]
        person_founder["The founder"]
    end
    subgraph repo["Repositories"]
        repo_infrastructure["infrastructure: the platform as code"]
        repo_cocreiamo["cocreiamo: the organization's monorepo"]
        repo_cocreiamo_private["cocreiamo-private: the organization's private monorepo"]
        repo_knowledge["knowledge: the organization's private knowledge"]
        repo_rogita["rogita: a private repository"]
        repo_sites["sites: the Worker that serves the sites"]
        repo_build_cache["build-cache: the Worker that gives credentials"]
        repo_publish["publish: copies a released image"]
        repo_cocreiamo_www["cocreiamo-www: a site"]
        repo_status["status: the Worker of the status pages"]
    end
    subgraph unit["Units of this repository"]
        unit_bootstrap["bootstrap: what the pipeline needs to run"]
        unit_organization["organization: who administers the cloud"]
        unit_source_control["source-control: rules of the repositories"]
        unit_dns["dns: forgets the zones the cells hold; deleted when every cell is applied"]
        unit_email["email: the sending account, its bounce topic and budget"]
        unit_edge["edge: forgets the redirects the cells hold; deleted when every cell is applied"]
        unit_sites["sites: the deploy token of the Worker and the registry of the sites"]
        unit_build_cache["build-cache: the bucket and tokens of the cache"]
        unit_backups["backups: the buckets and tokens of the nightly backups"]
        unit_ledger["ledger: the bucket under lock and the tokens of the metering ledger"]
        unit_status["status: database, queue and deploy token of the monitor"]
        unit_monitoring["monitoring: heartbeat of the drift check"]
        unit_access["access: the sign-in to the dashboard of the edge platform through the Workspace"]
        unit_cells["cells: one tenant each, with its zones, mail, sites, status pages and project"]
    end
    subgraph edge["Edge platform"]
        edge_zones["Zones, records, redirects, mail routing"]
        edge_sites_worker["Worker: sites"]
        edge_site_buckets["One bucket for each site"]
        edge_cache_worker["Worker: build-cache"]
        edge_cache_bucket["Bucket: build cache and mirror"]
        edge_backup_buckets["Buckets: nightly backups"]
        edge_ledger_bucket["Bucket: the metering ledger, locked"]
        edge_status_worker["Worker: status"]
        edge_site_list["The one list of the sites"]
        edge_status_store["Database and queue of the status pages"]
        edge_dashboard_sign_in["Identity provider and single sign-on connector of the dashboard"]
    end
    subgraph cloud["Cloud platform"]
        cloud_state["State, keys and the pipeline's identities"]
        cloud_organization["Organization, policies, projects of tenants"]
    end
    subgraph host["Hosting platform"]
        host_registry["Container registry"]
    end
    person_founder -->|"approves an apply"| repo_infrastructure
    unit_bootstrap -->|"creates, by hand"| cloud_state
    unit_organization -->|"declares"| cloud_organization
    unit_cells -->|"declares projects"| cloud_organization
    unit_monitoring -->|"is watched from outside"| cloud_state
    unit_cells -->|"declares zones, redirects and mail routing"| edge_zones
    unit_cells -->|"creates, with a token for each"| edge_site_buckets
    unit_cells -->|"writes the token in an Environment"| repo_cocreiamo_www
    unit_cells -->|"attaches the names"| edge_sites_worker
    unit_build_cache -->|"creates, with rules of age"| edge_cache_bucket
    unit_build_cache -->|"writes its tokens"| repo_build_cache
    unit_backups -->|"creates, with rules of age"| edge_backup_buckets
    unit_backups -->|"writes the credentials of the backup"| repo_cocreiamo
    unit_backups -->|"writes the credentials of the backup"| repo_cocreiamo_private
    repo_sites -->|"deploys"| edge_sites_worker
    repo_build_cache -->|"deploys"| edge_cache_worker
    repo_cocreiamo_www -->|"calls the workflow of a site"| repo_cocreiamo
    repo_cocreiamo -->|"uses its actions"| repo_sites
    repo_cocreiamo_www -->|"publishes, from main"| edge_site_buckets
    edge_sites_worker -->|"reads the live version"| edge_site_buckets
    person_visitor -->|"asks a page"| edge_sites_worker
    repo_publish -->|"writes the released image"| host_registry
    repo_infrastructure -->|"hands a key over, to propose updates"| repo_cocreiamo
    repo_infrastructure -->|"proposes updates, to every repository it lists"| repo_sites
    repo_infrastructure -->|"proposes updates; hands a key over, to mirror the client sites"| repo_cocreiamo_private
    unit_status -->|"creates"| edge_status_store
    unit_status -->|"writes its token"| repo_status
    unit_cells -->|"attaches the names status.<site>"| edge_status_worker
    repo_status -->|"deploys"| edge_status_worker
    edge_status_worker -->|"queues the checks, keeps what changes"| edge_status_store
    repo_cocreiamo -->|"sends a site's configuration, with a token of the run"| edge_status_worker
    person_visitor -->|"reads a status page"| edge_status_worker
    unit_sites -->|"writes"| edge_site_list
    edge_sites_worker -->|"reads which bucket to serve"| edge_site_list
    edge_status_worker -->|"reads which sites to check"| edge_site_list
    unit_ledger -->|"creates, with a lock without end"| edge_ledger_bucket
    unit_ledger -->|"writes the credentials of the ledger"| repo_cocreiamo
    unit_access -->|"adopts the identity provider; creates the connector and verifies the domain with a record"| edge_dashboard_sign_in
```
