package EveryZoneEnforcesHttpsAndModernTls {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement everyZoneEnforcesHttpsAndModernTls {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-the-readiness-triage-is-approved-as-recommended-and-the-structure-comes-first"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-hsts-for-subdomains-counts-only-the-names-that-serve-web-pages"; }
        doc /* The cell module shall set, for every zone it holds, the redirection
             * of every request in clear to HTTPS, TLS 1.2 as the lowest version
             * accepted, TLS 1.3 offered and a Strict-Transport-Security header
             * of six months at least, refusing a zone whose header covers
             * its subdomains while a name that serves web pages (one the edge
             * answers, the zone apex, www, or a site the cell serves or watches)
             * is not served by the edge or lies more than one level below the
             * zone, unless its record names who serves it over HTTPS under a
             * certificate of its own; the refusal names the records by their
             * keys. A name that serves no web page (mail, text and service
             * records and similar) is not counted. That the named host really
             * answers over HTTPS, and that a name of none of those kinds serves
             * no web page, is for the reviewer of the input, not for the check. */
        subject repo : Repository;
    }

    satisfy everyZoneEnforcesHttpsAndModernTls by infrastructure.repository;

    verification def test_every_zone_enforces_https_and_modern_tls {
        subject repo : Repository;
        objective { verify everyZoneEnforcesHttpsAndModernTls; }
    }

    verification def test_every_zone_enforces_https_and_modern_tls_detects_violation {
        subject repo : Repository;
        objective { verify everyZoneEnforcesHttpsAndModernTls; }
    }
}
