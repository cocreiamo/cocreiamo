/* The model of the factory: the actors, the use cases and the life of a work record
 * (work/2026-12-06-factory-requirements-for-review.md). Its concerns are in concerns/.
 * It loads after the stakeholders, which the root file cannot import.
 */
package FactoryModel {
    private import Shared::*;
    private import Stakeholders::*;

    // The factory: the autonomous agents that run in the workflows of the forge. Its concerns
    // are in requirements/concerns/; this package holds the actors, the use cases and the
    // life of a record (work/2026-12-06-factory-requirements-for-review.md).
    part def Person;
    part def Dispatcher;
    part def AuthorAgent;
    part def JudgeAgent;
    part def PublishingJob;
    part def MergeQueue;
    part def ModelService;
    // Whoever writes text that an agent may read: a fork author, a commenter, the author of a dependency.
    part def Attacker;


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
        transition stopByTheKillSwitchInReview first inReview then stopped;
        transition claimReleased first claimed then open;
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
}
