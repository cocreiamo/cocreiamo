package SignInIsCloudflareAccessAlone {
    private import Backstage::*;
    private import Traceability::*;

    requirement signInIsCloudflareAccessAlone {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The portal shall sign a person in only by the Cloudflare Access token: the backend adds the cfaccess provider and no other provider. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The company identity provider behind Access is the only door; a second provider is a second place to secure."; }
        subject portal : Portal;
    }

    satisfy signInIsCloudflareAccessAlone by backstage.portal;

    verification def test_sign_in_is_cloudflare_access_alone {
        subject portal : Portal;
        objective { verify signInIsCloudflareAccessAlone; }
    }

    verification def test_sign_in_is_cloudflare_access_alone_detects_violation {
        subject portal : Portal;
        objective { verify signInIsCloudflareAccessAlone; }
    }
}
