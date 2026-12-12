# Dashboard sign-in: through the Workspace, and the way back in

Every sign-in of the company domain to the dashboard of the edge platform
goes through the Google Workspace once the single sign-on connector is on
(decision `2026-12-10-cloudflare-dashboard-sign-in-goes-through-the-workspace`
of `architecture/decisions/`). The unit is `access/`. It adopts the
identity provider "Google (cocreiamo.com)" that already exists in Zero Trust
and never reads its client: the id and the secret of the Google OAuth client
live only in that identity provider, entered by the founder in the dashboard,
so no plan needs a credential and no file is uploaded anywhere.

While the connector is on, no password sign-in of the domain is left: if the
Workspace cannot sign anyone in, the only way back is the token of the last
section. The platform offers no administrator exempt from single sign-on
(read on 2026-12-10 in
https://developers.cloudflare.com/fundamentals/manage-members/dashboard-sso/,
which names this token as the plan for a lockout).

## Turning it on, once

1. **The identity provider exists**: Zero Trust, Integrations, Identity
   providers, "Google (cocreiamo.com)", type Google, PKCE on, using the one
   OAuth client "cloudflare-access" of project `cocreiamo-infrastructure`
   (consent screen Internal, so only members of the Workspace can sign in).
   The first plan imports it; it creates nothing and changes nothing of its
   client. To rotate the client secret, add a new secret to the OAuth client
   in the Google Cloud console, paste it into the identity provider in the
   dashboard, then disable the old one: the code does not undo it.
2. **Type Google, not Google Workspace.** Dashboard single sign-on accepts any
   identity provider of Zero Trust; Google Workspace adds only the groups of
   the Workspace, read through the Admin SDK, which nothing here uses.
   The dashboard single sign-on page names no type it requires (read on
   2026-12-11).
3. **The founder creates the way back in.** In the dashboard of the edge
   platform, Manage account, Account API tokens: a token named
   `sso-break-glass` with the one permission `SSO Connector Write` on the
   account, no end date and no address filter. Its value is kept in the
   founder's offline folder, beside the recovery codes of the accounts, and
   nowhere else: never in the repository, a state, a chat, a session or a
   secret store, because a copy encrypted there would need Google to be read,
   which is what failed when it is needed. Only the value is by hand: the
   token itself is declared in `access/access.tf` and adopted by its id
   (`adopted_tokens` in `access/variables.tf`), so the plan shows it imported
   with no change and `prevent_destroy` keeps the code from deleting it. If it
   is lost or leaked, the founder says so in the chat and the change to a new
   token is a decision, made in a pull request that replaces the declaration.
4. **The first plan of the new unit** is made from the maintainer's machine,
   which creates its state (`docs/runbooks/pipeline.md`).
5. **The pull request that adds the unit is merged and applied.** The apply
   imports the identity provider, creates the connector (still off) and the TXT
   record that verifies the domain; the platform polls the record for up to
   two days and sends an email with the result.
6. **The founder tries the sign-in.** In Zero Trust, Integrations, Identity
   providers, "Google (cocreiamo.com)": select Test, which must succeed.
7. **The connector is turned on** by a pull request that sets `enforced =
true` in `access/terragrunt.hcl`; after its apply, sign out and sign in
   again through the Workspace.
8. **Only the Workspace signs in.** In Zero Trust, Access controls,
   Applications, the application of the dashboard single sign-on,
   Authentication: turn off "Accept all available identity providers" and
   keep "Google (cocreiamo.com)" alone. Never delete its policy that admits the
   domain: it locks every administrator out.

## When the Workspace cannot sign anyone in

1. From any machine, with the token of step 3 (`sso-break-glass`), taken from the founder's
   offline folder, in the environment, and the account and connector ids (the account id is in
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
