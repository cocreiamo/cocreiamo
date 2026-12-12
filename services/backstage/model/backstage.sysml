/* Requirements of the portal of the organization: Backstage, a window on what git declares and
 * a form that opens pull requests.
 *
 * The form is the organization's (shared/requirements/requirements-model.md): a
 * requirement is identified by its name, and each verification is named
 * exactly like the automated test that implements it.
 */
package Backstage {

    enum def Trigger { enum commit; enum review; enum promotion; enum runtime; }
    metadata def FitnessFunction {
        :> annotatedElement : SysML::RequirementUsage;
        attribute trigger : Trigger [1];
    }

    part def System;
    part def Portal;

    part backstage : System {
        part portal : Portal {
            doc /* One Worker that fronts one container of Backstage, behind Cloudflare Access (ADR 0001). */
        }
    }

}
