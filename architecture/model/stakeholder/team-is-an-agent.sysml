package TeamIsAnAgent {
    private import Traceability::*;
    private import Structure::*;

    requirement teamIsAnAgent {
        doc /* A team shall be one agent, managed as a good developer is, whose
             * instances are its brain and body, and the reviewer
             * of a change shall be a different agent from its
             * author. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-a-team-is-an-agent"; }
        subject organization : Organization;
    }

    verification def validate_team_is_an_agent {
        subject organization : Organization;
        objective { verify teamIsAnAgent; }
    }
}
