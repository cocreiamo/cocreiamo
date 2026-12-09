package TeamIsAnAgent {
    private import Traceability::*;
    private import Structure::*;

    requirement teamIsAnAgent {
        doc /* A team shall be one agent, managed as a developer is, whose instances are its brain and body, with the reviewer of a change a different agent from its author. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-a-team-is-an-agent"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-a-team-is-an-agent), and the model keeps that decision as a requirement that checks can read. The founder approved this wording on 2026-12-06 (decision 2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform)."; }
        subject organization : Organization;
    }

    verification def inspection_team_is_an_agent {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify teamIsAnAgent; }
    }
}
