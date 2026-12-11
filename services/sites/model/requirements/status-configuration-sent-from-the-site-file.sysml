package StatusConfigurationSentFromTheSiteFile {
    private import Sites::*;
    private import Traceability::*;

    requirement statusConfigurationSentFromTheSiteFile {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* After a publication, the publisher shall send the site's
             * status.toml, or an empty configuration when the site has none,
             * to the monitor with a token of the run for the monitor's
             * audience, and shall fail when the file cannot be read or the
             * monitor refuses it. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-status-portal-and-no-backstage"; }
        subject publisher : Publisher;
    }

    satisfy statusConfigurationSentFromTheSiteFile by sites.publisher;

    verification def test_status_configuration_sent_from_the_site_file {
        subject publisher : Publisher;
        objective { verify statusConfigurationSentFromTheSiteFile; }
    }

    verification def test_status_configuration_sent_from_the_site_file_detects_violation {
        subject publisher : Publisher;
        objective { verify statusConfigurationSentFromTheSiteFile; }
    }
}
