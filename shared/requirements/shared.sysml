/* The structure that the requirements of the shared folder refer to.
 *
 * Conventions (requirements/requirements-model.md)
 * - Each requirement is a file of its own in requirements/, named like it in kebab
 *   case: the requirement, its source, its `satisfy` line and its verifications.
 *   This file holds the parts and the definitions that they import.
 * - A requirement states what the repository must do. It never names a product.
 * - A part is what satisfies it; `satisfy` links a part to the requirements it fulfils.
 * - Each verification is named exactly like the automated test that implements it.
 * - Every requirement is a fitness function with a companion test, named like it
 *   with the suffix _detects_violation, that feeds it a deliberately wrong input.
 * - Every requirement names its source (requirements/traceability.sysml).
 */
package Shared {

    part def Toolchain;
    part def ResourceOwner;
    part def ReleaseGate;
    part def StatusSite;
    part def PersonalAssistant;
    part def Router;
    part def ProductObservability;
    part def BackupService;

    // When a fitness function runs.
    enum def Trigger {
        enum commit;     // at every commit
        enum review;     // on a pull request, before the merge
        enum promotion;  // after the merge, when something is released or applied
        enum runtime;    // against the running system
    }
    // Marks a requirement that is an automated, objective check. The enumeration
    // and the marker are those of requirements/requirements-model.md.
    metadata def FitnessFunction {
        :> annotatedElement : SysML::RequirementUsage;
        attribute trigger : Trigger [1];
    }

    part toolchain : Toolchain {
        doc /* The tools of mise.toml and the scripts of mise-tasks/. */
    }
    part owners : ResourceOwner;
    part gate : ReleaseGate;
    part statusSite : StatusSite;
    part assistant : PersonalAssistant;
    part router : Router;
    part observability : ProductObservability;
    part backups : BackupService;

}

