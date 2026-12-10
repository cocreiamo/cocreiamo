---
id: "2026-12-10-the-client-projects-are-wholly-under-code"
scope: infrastructure
title: "Everything in the client projects is held by the cell, or turned off"
type: work-item
state: open
owner: platform
author: "platform / reverse-drift"
priority: high
created: "2026-12-10"
satisfies: everyResourceThatExistsIsHeldOrDeclared
outcome: change
links: []
touches:
  - "infrastructure/modules/cell/tagging.tf"
  - "infrastructure/cells/clients"
---

# Everything in the client projects is held by the cell, or turned off

## Description

The inventory read on 2026-12-10 of the two client projects lists, besides what the cell holds: the two Cloud Run services and their revisions, a Cloud Run domain mapping, its record in the client's zone, about 36 enabled interfaces, a notification channel of a budget, the default compute service account, and the log buckets and sinks `_Default` and `_Required`. The services, the mapping and the interface of Cloud Run are adopted by the change that adds `modules/cell/tagging.tf`; revisions, buckets, sinks, the default service account and the interfaces Google turns on in every project are declared as the platform's own in `infrastructure/names/reality.cue`.

What remains, each a step the founder approves through a plan:

1. Write `server_side_tagging` (container configuration, host name, start-up boost) into the encrypted inputs of the two client cells, read from the running services; until then the cell plans nothing for them. Writing an encrypted input decrypts the file, which an agent does not do.
2. Adopt the record `metrics.` of each client zone through the `records` input with its identifier, if the reverse check finds it held by no state.
3. Adopt the notification channel of the budget, or delete it if the budget that used it is gone.
4. Turn off the interfaces the projects do not need: every enabled interface that is neither Google's default nor needed by a resource of the cell (`run.googleapis.com`). Seen on 2026-12-10: appoptimize, artifactregistry, backupdr, billingbudgets, cloudbilling, cloudresourcemanager, containerregistry, iam, iamcredentials, pubsub, recommender, secretmanager, servicenetworking, sts. The cell's own calls are counted against the project of the infrastructure (`user_project_override`), so they do not need them in the client project. Before turning off artifactregistry and containerregistry, check with Cloud Run's documentation that a service whose image is in another project's registry keeps starting new instances. Turning an interface off is a plan that imports it and then destroys it, which the pipeline does not approve by itself (ADR-0021).
5. Give the tagging servers a service account of their own with no role, in place of the default compute one, which holds Editor on the project.

The module reads `server_side_tagging`, `budget_channel`, `interfaces_off` and an entry of `records`; once they are in the inputs, the plan of each client cell imports the two services, the interface of Cloud Run, the domain mapping, the record, the channel and the interfaces to turn off, and changes nothing. Removing `interfaces_off` from the inputs in a second change then turns those interfaces off: that plan destroys them, which the founder approves (ADR-0021). `artifactregistry` and `containerregistry` are kept until Cloud Run's documentation is read on whether pulling the vendor's public image needs them.

## Writing the inputs

Run by the founder on their own machine, from `infrastructure/`, once per client cell; it reads the values from the running resources with the founder's sign-in and writes them encrypted with `sops set`, printing nothing. Nothing in it names a client: the cell, the project and the zone key come from the environment.

```sh
# CELL: the cell's folder, e.g. cells/clients/<codename>; PROJECT: its project id;
# ZONE_KEY: the key of the client's zone in the cell's inputs (<codename>-<n>).
: "${CELL:?}" "${PROJECT:?}" "${ZONE_KEY:?}" "${CLOUDFLARE_API_TOKEN:?}"
F="$CELL/inputs.enc.yaml"
R=europe-west1
S=$(gcloud run services describe gtm-server --region "$R" --project "$PROJECT" --format=json)
# The container configuration the tagging server runs with.
CONFIG=$(jq -r '.spec.template.spec.containers[0].env[] | select(.name=="CONTAINER_CONFIG").value' <<<"$S")
# Whether the servers start with a boost of processor, as the setup left them.
BOOST=$(jq '.spec.template.metadata.annotations["run.googleapis.com/startup-cpu-boost"] == "true"' <<<"$S")
# The client's name the site sends measurements to (the domain mapping).
HOST=$(gcloud beta run domain-mappings list --region "$R" --project "$PROJECT" --format='value(metadata.name)')
sops set "$F" '["server_side_tagging"]' "$(jq -nc --arg c "$CONFIG" --arg h "$HOST" --argjson b "$BOOST" '{container_config:$c, hostname:$h, startup_cpu_boost:$b}')"

# The channel the budget alert mails.
C=$(gcloud beta monitoring channels list --project "$PROJECT" --format=json | jq -c '.[0]')
sops set "$F" '["budget_channel"]' "$(jq -c '{id:(.name|split("/")|last), display_name:.displayName, email:.labels.email_address}' <<<"$C")"

# The record of HOST in the client's zone on Cloudflare, adopted by its identifier.
ZONE_ID=$(sops decrypt --extract "[\"zones\"][\"$ZONE_KEY\"][\"id\"]" "$F")
REC=$(curl -sf -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/dns_records?name=$HOST" | jq -c '.result[0]')
KEY="$ZONE_KEY/$(jq -r .type <<<"$REC")/$(printf %s "$HOST" | sha256sum | cut -c1-8)"
sops set "$F" "[\"records\"][\"$KEY\"]" "$(jq -c --arg z "$ZONE_KEY" '{zone:$z, id, name, type, content, ttl, proxied}' <<<"$REC")"

# Every enabled interface that is neither Google's default nor needed by the cell.
KEEP='apptopology analyticshub bigquery bigqueryconnection bigquerydatapolicy bigquerydatatransfer bigquerymigration bigqueryreservation bigquerystorage dataform dataplex datastore logging monitoring sql-component storage-component storage cloudtrace cloudapis storage-api servicemanagement serviceusage telemetry run artifactregistry containerregistry'
OFF=$(gcloud services list --enabled --project "$PROJECT" --format='value(config.name)' \
  | grep -vxF -f <(for k in $KEEP; do echo "$k.googleapis.com"; done) \
  | jq -Rn '[inputs | {(.): {reason: "not used by any resource of the cell; turned on by a setup or by hand"}}] | add // {}')
sops set "$F" '["interfaces_off"]' "$OFF"
```

## Log

- 2026-12-10: written from the inventory of the two client projects.
