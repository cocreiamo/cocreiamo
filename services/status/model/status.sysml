/* Requirements of the monitor and status pages of the sites.
 *
 * The form is the organization's (shared/requirements/requirements-model.md): a
 * requirement is identified by its name, and each verification is named
 * exactly like the automated test that implements it.
 */
package Status {

    enum def Trigger { enum commit; enum review; enum promotion; enum runtime; }
    metadata def FitnessFunction {
        :> annotatedElement : SysML::RequirementUsage;
        attribute trigger : Trigger [1];
    }

    part def System;
    part def Monitor;

    part status : System {
        part monitor : Monitor {
            doc /* One Worker: a schedule that queues the checks, a consumer
                 * that makes them and keeps only changes, and the status page
                 * of each site (ADR 0001). */
        }
    }

}
