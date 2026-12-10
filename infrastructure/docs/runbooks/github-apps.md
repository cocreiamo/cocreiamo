# The GitHub Apps: create one, change one

Each App of the organization, and each App of someone else installed on it,
has a file in `apps/` ([ADR-0018](../adr/0018-github-apps-from-manifests.md)).
Every plan compares the Apps and their installations with the files and
fails on a difference (`mise run pipeline:apps` runs the comparison alone,
with your own sign-in). Whether a job needs an App of its own is decided by
the skill [infrastructure-github-apps](../../skills/infrastructure-github-apps/SKILL.md).

## Create an App

1. Write its file in `apps/`, named after the App, in the platform's
   manifest format, and open a pull request. Its plan fails until the App
   exists and is installed: that is expected.
2. Once the file is merged, the founder creates the App from the file
   through the manifest flow: a form posting the file to
   `https://github.com/organizations/cocreiamo/settings/apps/new`, one
   click, and the code it returns exchanged for the App's key, which is
   piped to `mise run secrets:set -- <NAME>` unseen. The key is never shown.
3. The founder installs it on the repositories it needs, and only those.
4. The App is recorded in `configured-by-hand.yaml`, and its key handed to
   its Environment (`secrets/handovers`).

## Change an App

1. Change its file and open a pull request; its plan fails, naming the
   difference.
2. Once merged, the change is made by hand in the App's settings, then
   accepted on each installation (the installation's page asks).
3. The next plan or drift check passes.

## A drift on an App

The drift record names the file and what differs. If the change on the
platform was meant, write it in the file; if not, undo it on the platform.
