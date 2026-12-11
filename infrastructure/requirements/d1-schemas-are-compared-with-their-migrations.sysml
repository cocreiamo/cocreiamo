package D1SchemasAreComparedWithTheirMigrations {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement d1SchemasAreComparedWithTheirMigrations {
        doc /* Every plan and the daily drift check shall compare the schema of each D1
             * database of the Workers with the schema its migrations describe, with Atlas,
             * and report a difference as an object and an action, without any row or value. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::adr; adr = "0010"; }
        subject pipe : Pipeline;
    }

    satisfy d1SchemasAreComparedWithTheirMigrations by infrastructure.pipeline;

    verification def test_d1_schemas_are_compared_with_their_migrations {
        subject sys : System;
        objective { verify d1SchemasAreComparedWithTheirMigrations; }
    }
}
