# backstage

The portal of the organization: Backstage as it comes, behind Cloudflare Access, in one container that a Worker wakes. It shows what the repositories declare (catalog, users and teams, the status of their workflows) and one form, the template «static site», which opens a pull request adding a site folder, its `catalog-info.yaml` and a short workflow to an `org-*` repository. Nothing is applied from here: the pull request is merged by the usual rules and GitHub Actions does the rest.

The design is in [`docs/adr/`](docs/adr/README.md).

## What the portal needs once

- A GitHub App named for Backstage, installed on the organization, with read of contents, metadata, actions and members, and write of pull requests and contents (to open a pull request from a branch it creates); no administration and no merge.
- Its identifier, client identifier, client secret, private key and webhook secret, and the team name and the audience of the Access application, as secrets of the Worker under these names: `BACKSTAGE_GITHUB_APP_ID`, `BACKSTAGE_GITHUB_APP_CLIENT_ID`, `BACKSTAGE_GITHUB_APP_CLIENT_SECRET`, `BACKSTAGE_GITHUB_APP_PRIVATE_KEY`, `BACKSTAGE_GITHUB_APP_WEBHOOK_SECRET`, `CLOUDFLARE_ACCESS_TEAM_NAME`, `CLOUDFLARE_ACCESS_AUDIENCE`.
- The `Workers Paid` plan of Cloudflare, which Containers need.
