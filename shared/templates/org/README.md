# Organization repository template

The content every `org-<name>` repository starts from. A new repository is created from it (a template repository, or the files copied in), then the placeholders in angle brackets are filled in. Templates only add new files: nothing here edits a file that exists.

## What an organization repository holds

- One folder per project, each with its `catalog-info.yaml` (the Backstage descriptor of the project) and its own workflow caller.
- `infrastructure/`: the OpenTofu of the organization, which calls the module `infrastructure/modules/org-zone` of `cocreiamo/cocreiamo` (the DNS zone, its hostnames, the buckets of its sites).
- `CODEOWNERS`: only the paths that cannot be undone or that grant power (see below). Everything else merges on green checks without a review.

## Project kinds

| Kind            | Folder of the template      | Workflow it calls                                                         |
| --------------- | --------------------------- | ------------------------------------------------------------------------- |
| Static site     | `projects/static-site/`     | `site.yml` of `cocreiamo/cocreiamo`                                       |
| WordPress theme | `projects/wordpress-theme/` | `wordpress-build.yml` and `wordpress-deploy.yml` of `cocreiamo/cocreiamo` |

A caller is copied to `.github/workflows/<project>.yml` from the `workflow.yml.example` of its kind, and `catalog-info.yaml` to the project's folder.

## Pinned by commit

A caller names the reusable workflow by the full SHA of a commit of `cocreiamo/cocreiamo`, never by a branch, and passes the same SHA as `tools-ref` so that the actions it runs are those of the same commit. The update bot moves the pin. The SHA in `workflow.yml.example` of the WordPress kind is `<commit-with-the-wordpress-workflows>`: write the commit of `cocreiamo/cocreiamo` that holds `wordpress-build.yml` and `wordpress-deploy.yml`.

## What a review is for

`CODEOWNERS` lists `.github/workflows/**`, the permissions, the references to secrets and the infrastructure modules. A change to any of them needs the founder's review; any other change merges alone once the required checks are green. A zone and a bucket carry `prevent_destroy`, so a plan that would destroy one fails; everything else is undone by a revert.

## Names

No real name of a client is written in a public repository: a project of a client in a private organization repository carries a codename.
