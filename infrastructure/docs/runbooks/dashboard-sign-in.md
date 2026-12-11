# Dashboard sign-in: through the Workspace, and the way back in

Every sign-in of the company domain to the dashboard of the edge platform
goes through the Google Workspace once the single sign-on connector is on
(decision `2026-12-10-cloudflare-dashboard-sign-in-goes-through-the-workspace`
of `architecture/decisions/`). The unit is `access/`; the secret that holds
the client of the Google sign-in is declared in `bootstrap/sign-in-client.tf`.

While the connector is on, no password sign-in of the domain is left: if the
Workspace cannot sign anyone in, the only way back is the token of the last
section. The platform offers no administrator exempt from single sign-on
(read on 2026-12-10 in
https://developers.cloudflare.com/fundamentals/manage-members/dashboard-sso/,
which names this token as the plan for a lockout).

## Turning it on, once

Until step 2 is done, every plan leaves `access/` out with a warning that
names the unit and the secret (`tools/src/pipeline/plan.ts`), and fails
nothing.

1. **The bootstrap is applied** with the secret, who reads it and who lists
   its versions (`docs/runbooks/bootstrap.md`).
2. **The founder puts the client in the secret, in the Google Cloud console,
   project `cocreiamo-infrastructure`.** In APIs and Services, Credentials:
   open the OAuth client used by Cloudflare Access, or, if there is none,
   Create credentials, OAuth client ID, type **Web application** (the consent
   screen is Internal, members of the organization only). Its authorised
   JavaScript origin is `https://<team name>.cloudflareaccess.com` and its
   authorised redirect URI
   `https://<team name>.cloudflareaccess.com/cdn-cgi/access/callback` (the
   team name is in Zero Trust, Settings, Team name and domain). Add a new
   client secret and download the client's JSON file: it has the form
   `{"web": {"client_id": "...", "client_secret": "...", ...}}`, which the
   unit reads as it is. In Security, Secret Manager, open
   `cloudflare-sign-in-client`, New version, upload that file unchanged.
   Delete the downloaded file, and disable the client's older secret. The
   value is never pasted into a chat, a terminal of a session or a
   repository.
3. **The founder creates the way back in.** In the dashboard of the edge
   platform, Manage account, Account API tokens: a token with the one
   permission `SSO Connector Edit` on the account. Write it where the
   recovery codes of the accounts are kept offline, never in the repository:
   a copy encrypted there would need Google to be read, which is what failed
   when it is needed.
4. **The first plan of the new unit** is made from the maintainer's machine,
   which creates its state (`docs/runbooks/pipeline.md`).
5. **The pull request that adds the unit is merged and applied.** The apply
   creates the identity provider, the connector (still off) and the TXT
   record that verifies the domain; the platform polls the record for up to
   two days and sends an email with the result.
6. **The founder tries the sign-in.** In Zero Trust, Integrations, Identity
   providers, Google Workspace: open the link the platform gives to
   authorise it to read the groups, then select Test. Both must succeed.
7. **The connector is turned on** by a pull request that sets `enforced =
true` in `access/terragrunt.hcl`; after its apply, sign out and sign in
   again through the Workspace.
8. **Only the Workspace signs in.** In Zero Trust, Access controls,
   Applications, the application of the dashboard single sign-on,
   Authentication: turn off "Accept all available identity providers" and
   keep Google Workspace alone. Never delete its policy that admits the
   domain: it locks every administrator out.

## When the Workspace cannot sign anyone in

1. From any machine, with the token of step 3 in the environment and the
   account and connector ids (the account id is in
   `modules/platform-contract/contract.json`; the connector id is listed by
   `GET /accounts/{account_id}/sso_connectors`):

   ```sh
   curl "https://api.cloudflare.com/client/v4/accounts/{account_id}/sso_connectors/{sso_connector_id}" \
     --request PATCH --header "Authorization: Bearer $CLOUDFLARE_API_TOKEN" \
     --json '{"enabled": false}'
   ```

2. Sign in with the account's password and its second factor.
3. Open a pull request that sets `enforced = false`, so that the next apply
   does not turn the connector on again while the Workspace is down; when it
   is back, a second pull request sets it to `true`.
4. The use is in the audit log of the account; write it in the work record
   of the incident.
