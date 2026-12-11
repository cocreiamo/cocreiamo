/* Requirements of the service that gives a job the credentials to write
 * the build cache.
 *
 * The form is the organization's (shared/requirements/requirements-model.md): a
 * requirement is identified by its name, and each verification is named
 * exactly like the automated test that implements it.
 */
package BuildCache {

    enum def Trigger { enum commit; enum review; enum promotion; enum runtime; }
    metadata def FitnessFunction {
        :> annotatedElement : SysML::RequirementUsage;
        attribute trigger : Trigger [1];
    }

    part def System;
    part def Issuer;

    part buildCache : System {
        part issuer : Issuer {
            doc /* One Worker, which verifies the token of a job and signs
                 * credentials of the storage for it (ADR 0001), and speaks the
                 * cache protocol of the build tool, storing what a writer sends
                 * through its binding to the bucket (ADR 0002). */
        }
    }

}
