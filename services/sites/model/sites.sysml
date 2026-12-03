/* Requirements of the repository that serves and publishes the sites.
 *
 * The form is the organization's (shared/requirements/requirements-model.md): a
 * requirement is identified by its name, and each verification is named
 * exactly like the automated test that implements it.
 *
 * The package SiteStandards holds what the repository of a site must meet.
 * The repository of a site keeps no model of its own: it takes these.
 */
package Sites {

    enum def Trigger { enum commit; enum review; enum promotion; enum runtime; }
    metadata def FitnessFunction {
        :> annotatedElement : SysML::RequirementUsage;
        attribute trigger : Trigger [1];
    }

    part def System;
    part def Server;
    part def Publisher;
    part def Site;

    part sites : System {
        part server : Server {
            doc /* One Cloudflare Worker, which reads the R2 bucket of the
                 * site a request names (ADR 0001). */
        }
        part publisher : Publisher {
            doc /* The command bin/site.mjs and the GitHub action that runs
                 * it from the repository of a site. */
        }
    }
    part site : Site {
        doc /* A site as its repository builds it and publishes it here. */
    }

}
