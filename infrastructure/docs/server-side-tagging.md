# Server-side tagging of a tenant's site

What runs in the cloud project of a tenant that measures its site through server-side tagging, how it is configured, what data passes through it and who owns what. The code is `modules/cell/tagging.tf`; it derives every value from what the cell's encrypted inputs already hold (the project and the one zone of the tenant), so nothing that tells who the tenant is is written here.

## What it is

A site's tag manager can send the measurements of a visit to a server instead of sending them from the browser to each analytics vendor. The browser calls one address on the tenant's own domain; the server, configured by the tenant's tag manager container, forwards what the container's rules say to the vendors it names. The vendor of the tag manager publishes the server as a container image and a setup that deploys it to Cloud Run.

## What runs

| Service              | What it does                                                                                                             |
| -------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| `gtm-server`         | The tagging server: receives the measurements from the visitors' browsers and forwards them as the container's rules say |
| `gtm-preview-server` | The preview server: serves the debug and preview mode of the tag manager, used by whoever edits the container            |

Both were made in April 2026 by the vendor's setup and were left out when the tenants' projects were adopted by the code; they are adopted as they run, with no change.

## How it is configured

- **Image**: `gcr.io/cloud-tagging-10302018/gtm-cloud-image`, deployed by the tag `stable`; every revision of both servers runs the digest `sha256:0f47d39232469cd54cb30c30a8e3b5c17d9bae0e19686ad387624ccabb2a10a7` (read on 2026-12-10). Moving the code to the digest makes a new revision with the same image, so it is its own change (`work/2026-12-10-the-tagging-servers-run-an-image-pinned-by-digest.md`).
- **Region**: `europe-west1`.
- **Scaling**: at most two instances of each server, one request at a time per instance, 0.5 processor and 256 MiB each, processor only while a request is served; a start-up boost of the processor in one tenant's project and not in the other's, as the setup left them; the code does not hold the boost (`ignore_changes`), so each project keeps its own.
- **Access**: open to everyone (`invoker_iam_disabled`), because the visitors' browsers call it; all ingress.
- **Identity**: the default compute service account of the project, as the setup made it. Google's default gives it the role Editor on the project; a service account of its own with no role is the narrower choice (`work/2026-12-10-the-client-projects-are-wholly-under-code.md`).
- **Configuration**: `CONTAINER_CONFIG` names the tenant's container; `RUN_AS_PREVIEW_SERVER` says which server is which; `PREVIEW_SERVER_URL` is the address of the preview server, made from the project's number. The code does not hold these variables (`ignore_changes`): the container's name is a value only the running service holds and the cell's inputs do not, and writing it would need a person to type it. A change of them is made in the tag manager's setup, not here.
- **Custom domain**: `metrics.` under the tenant's domain, mapped by Cloud Run to `gtm-server` with a certificate Google manages; its record in the tenant's zone on Cloudflare points to `ghs.googlehosted.com`.

## What data passes through it

The measurements the tenant's container collects on its site: for each visit the address of the page, the referrer, the browser's user agent and IP address, the identifiers of the analytics cookies the container sets, and the events the container's rules send. What is forwarded, and to whom, is decided by the tenant's container, not by this code. Cloud Run writes request logs to the project's `_Default` bucket, kept 30 days by Google's default.

## Who owns what

| What                                                     | Who                                                                                    |
| -------------------------------------------------------- | -------------------------------------------------------------------------------------- |
| The decision to measure, the container and its rules     | the tenant, controller of the visitors' data                                           |
| The project, the servers, their configuration and domain | Cocreiamo, processor on behalf of the tenant (`docs/privacy/records-of-processing.md`) |
| The infrastructure the servers run on                    | Google, our sub-processor                                                              |
| The image of the server                                  | the vendor of the tag manager (Google)                                                 |
