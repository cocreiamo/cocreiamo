package AnAdoptedTextKeepsItsAuthorsLicence {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement anAdoptedTextKeepsItsAuthorsLicence {
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::adr; adr = "0014"; }
        @Source { kind = SourceKind::adr; adr = "0001"; }
        doc /* A text adopted from another project shall keep the licence its authors
             * gave it, shall name those authors in its copyright information, and its
             * licence text shall be kept with the repository. */
        subject repo : Repository;
    }

    satisfy anAdoptedTextKeepsItsAuthorsLicence by infrastructure.repository;

    verification def test_an_adopted_text_keeps_its_authors_licence {
        subject repo : Repository;
        objective { verify anAdoptedTextKeepsItsAuthorsLicence; }
    }
}
