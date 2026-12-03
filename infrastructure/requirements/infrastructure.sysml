/* The structure that the requirements of the infrastructure repository refer to.
 *
 * Conventions (shared/requirements/requirements-model.md)
 * - Each requirement is a file of its own in requirements/, named like it in kebab
 *   case: the requirement, its source, its `satisfy` line and its verifications.
 *   This file holds the parts and the definitions that they import.
 * - A requirement states what the system must do. It never names a product.
 * - A product is a part; its doc says which product fills the role today.
 * - Each verification is named exactly like the automated test that implements it:
 *   test_<requirement name in snake case>[_<what it checks>]; the legacy form
 *   test_R<id>_<what it checks> is kept for the tests that carry it.
 * - Every requirement names its source with `@Source` (requirements/traceability.sysml):
 *   an ADR of docs/adr/, or a stakeholder requirement or a decision of the
 *   architecture repository by its id.
 */
package Infrastructure {

    // ---- When a requirement is verified -----------------------------------
    // The four moments of the organization's standard (shared/skills/running-tests.md).

    enum def Trigger { enum commit; enum review; enum promotion; enum runtime; }
    metadata def FitnessFunction {
        :> annotatedElement : SysML::RequirementUsage;
        attribute trigger : Trigger [1];
    }

    // ---- Structure -------------------------------------------------------

    part def System;
    part def Repository;
    part def Pipeline;
    part def StateStore;
    part def KeyService;
    part def SecretFiles;
    part def IdentityFederation;
    part def Toolchain;

    // A platform whose resources the repository describes and changes.
    abstract part def ManagedPlatform;
    part def CloudPlatform :> ManagedPlatform;
    part def CodeHostingPlatform :> ManagedPlatform;
    part def EdgePlatform :> ManagedPlatform;

    part infrastructure : System {
        doc /* The whole: the repository, the pipeline that applies it, what
             * the pipeline needs to run, and the platforms it manages. */

        part repository : Repository {
            doc /* The public git repository cocreiamo/infrastructure on
                 * GitHub, with OpenTofu code composed by Terragrunt
                 * (ADR 0003). */
        }
        part pipeline : Pipeline {
            doc /* GitHub Actions workflows on GitHub-hosted runners, running
                 * Terragrunt and OpenTofu, with no orchestrator
                 * (ADR 0007). */
        }
        part stateStore : StateStore {
            doc /* One private Google Cloud Storage bucket in the European
                 * Union, with object versioning (ADR 0004). */
        }
        part keyService : KeyService {
            doc /* Google Cloud KMS: one key for state and plans, one for the
                 * read-only secrets, one for the secrets that can change
                 * resources (ADR 0004, 0005). */
        }
        part secretFiles : SecretFiles {
            doc /* SOPS files in the repository, read by Terragrunt
                 * (ADR 0005). */
        }
        part identityFederation : IdentityFederation {
            doc /* Workload Identity Federation between GitHub Actions and
                 * Google Cloud, with two service accounts and two GitHub
                 * Environments, plan and apply (ADR 0006). */
        }
        part googleCloud : CloudPlatform {
            doc /* Google Cloud: also hosts the state store, the key service
                 * and the federation. */
        }
        part github : CodeHostingPlatform {
            doc /* The GitHub organization cocreiamo: also hosts the
                 * repository and the pipeline. */
        }
        part cloudflare : EdgePlatform {
            doc /* Cloudflare: zones, records and the other services. */
        }
    }

    part toolchain : Toolchain {
        doc /* mise, OpenTofu, Terragrunt, SOPS, cf-terraforming, tflint,
             * trivy, actionlint, zizmor, gitleaks, REUSE, Renovate, the
             * SysML v2 Pilot Implementation (ADR 0003). */
    }
}
