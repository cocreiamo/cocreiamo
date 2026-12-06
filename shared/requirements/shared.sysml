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

    // The factory: the autonomous agents that run in the workflows of the forge. The concerns
    // are the founder's; every requirement of the factory frames at least one of them
    // (review file work/2026-12-06-factory-requirements-for-review.md).
    part def Founder;
    part def Person;
    part def Dispatcher;
    part def AuthorAgent;
    part def JudgeAgent;
    part def PublishingJob;
    part def MergeQueue;
    part def ModelService;
    // Whoever writes text that an agent may read: a fork author, a commenter, the author of a dependency.
    part def Attacker;

    concern def StolenCredential {
        doc /* A model key, a token or a key of an App is read from a run and used elsewhere. */
        subject tools : Toolchain;
        stakeholder founder : Founder;
    }
    concern def RunawaySpend {
        doc /* Runs, turns or retries spend the quota, the minutes or the money without bound. */
        subject tools : Toolchain;
        stakeholder founder : Founder;
    }
    concern def SelfModification {
        doc /* An agent changes the rules, the workflows or the rights that govern agents. */
        subject tools : Toolchain;
        stakeholder founder : Founder;
    }
    concern def CollidingWork {
        doc /* Two runs, two lots or a lot and a person change the same thing, or a run builds on a record that has changed. */
        subject tools : Toolchain;
        stakeholder founder : Founder;
    }
    concern def UntrustedInstruction {
        doc /* Text that a stranger or a dependency wrote becomes the instruction of an agent. */
        subject tools : Toolchain;
        stakeholder founder : Founder;
    }
    concern def UnjudgedChange {
        doc /* A change reaches the default branch without a fresh reader's verdict on the commit that merges. */
        subject tools : Toolchain;
        stakeholder founder : Founder;
    }
    concern def UnstoppableAgent {
        doc /* The founder cannot stop the agents, or a record cannot leave a state. */
        subject tools : Toolchain;
        stakeholder founder : Founder;
    }
    concern def VendorOutage {
        doc /* The model vendor refuses, is unavailable or changes its terms, and the factory stops or misbehaves. */
        subject tools : Toolchain;
        stakeholder founder : Founder;
    }

    use case def RunARecord {
        subject tools : Toolchain;
        actor dispatcher : Dispatcher;
        actor author : AuthorAgent;
        actor publisher : PublishingJob;
        actor founder : Founder;
        actor attacker : Attacker;
    }
    use case def JudgeALot {
        subject tools : Toolchain;
        actor judge : JudgeAgent;
        actor queue : MergeQueue;
        actor person : Person;
        actor attacker : Attacker;
    }
    use case def StopTheFactory {
        subject tools : Toolchain;
        actor founder : Founder;
        actor dispatcher : Dispatcher;
        actor model : ModelService;
    }
    use case def ChangeAgentConfiguration {
        subject tools : Toolchain;
        actor founder : Founder;
        actor person : Person;
        actor author : AuthorAgent;
        actor attacker : Attacker;
    }

    // The life of a work record that the factory runs. Every state but merged and dropped has
    // an exit (everyStateOfARecordHasAWayOut).
    state def RecordLife {
        entry; then open;
        state open;
        state claimed;
        state running;
        state inReview;
        state rejected;
        state stopped;
        state merged;
        state dropped;
        transition claim first open then claimed;
        transition begin first claimed then running;
        transition publish first running then inReview;
        transition runFailed first running then open;
        transition runCancelledByAChange first running then open;
        transition stopByTheKillSwitch first running then stopped;
        transition stopByTheCap first open then stopped;
        transition stopByTheAttemptLimit first rejected then stopped;
        transition judgeBlocks first inReview then rejected;
        transition judgeWithoutVerdict first inReview then rejected;
        transition fixAfterRejection first rejected then open;
        transition queueRemoves first inReview then open;
        transition personEditsTheBranch first inReview then stopped;
        transition queueMerges first inReview then merged;
        transition founderReopens first stopped then open;
        transition founderDrops first stopped then dropped;
        transition recordDropped first open then dropped;
    }

    part toolchain : Toolchain {
        doc /* The tools of mise.toml and the scripts of mise-tasks/. */
    }
    part owners : ResourceOwner;
    part gate : ReleaseGate;

}

