package RequestPathResolvedOrRefused {
    private import Sites::*;
    private import Traceability::*;

    requirement requestPathResolvedOrRefused {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The server shall resolve the path of a request to a file of the live version, to a redirect to a folder, or to a refusal when the path is malformed, has an empty segment, climbs out of its folder or names a hidden or build file, for any text a visitor sends. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A path must never reach a file the site did not publish for the visitor."; }
        subject server : Server;
    }

    satisfy requestPathResolvedOrRefused by sites.server;

    verification def test_request_path_resolved_or_refused {
        subject server : Server;
        objective { verify requestPathResolvedOrRefused; }
    }

    verification def test_request_path_resolved_or_refused_for_any_text {
        subject server : Server;
        objective { verify requestPathResolvedOrRefused; }
    }

    verification def test_request_path_resolved_or_refused_for_any_text_detects_violation {
        subject server : Server;
        objective { verify requestPathResolvedOrRefused; }
    }
}
