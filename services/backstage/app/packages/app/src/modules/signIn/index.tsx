import { ProxiedSignInPage } from "@backstage/core-components";
import { createFrontendModule, SignInPageBlueprint } from "@backstage/frontend-plugin-api";

// Sign-in is the company's Google identity provider behind Cloudflare Access: the browser
// already carries the Access token, and the backend's cfaccess provider turns it into a user.
export const signInModule = createFrontendModule({
    pluginId: "app",
    extensions: [
        SignInPageBlueprint.make({
            params: {
                loader: async () => (props) => <ProxiedSignInPage {...props} provider="cfaccess" />,
            },
        }),
    ],
});
