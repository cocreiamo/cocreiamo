package BrandNamesMayBeWritten {
    private import Traceability::*;
    private import Structure::*;

    requirement brandNamesMayBeWritten {
        doc /* Brand names shall be allowed in the repositories, and the real names of
             * tenants and the names of persons shall not appear in them. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-brand-names-may-be-written-rogita-is-the-first"; }
        subject organization : Organization;
    }

    verification def validate_brand_names_may_be_written {
        subject organization : Organization;
        objective { verify brandNamesMayBeWritten; }
    }
}
