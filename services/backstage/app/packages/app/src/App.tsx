import { createApp } from "@backstage/frontend-defaults";
import { signInModule } from "./modules/signIn";

// The plugins are discovered from packages/app/package.json (app.packages in app-config.yaml).
export default createApp({
    features: [signInModule],
});
