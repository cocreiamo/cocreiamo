package AWordPressThemeIsBuiltLintedAndPackedFromItsLockFile {
    private import Sites::*;
    private import Traceability::*;

    requirement aWordPressThemeIsBuiltLintedAndPackedFromItsLockFile {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The build of a WordPress theme shall install its packages from the lock file, build for production, lint every PHP file, and pack only the compiled assets; a build that wrote no minified script shall fail. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject publisher : Publisher;
    }

    satisfy aWordPressThemeIsBuiltLintedAndPackedFromItsLockFile by sites.publisher;

    verification def test_a_wordpress_theme_is_built_linted_and_packed_from_its_lock_file {
        subject publisher : Publisher;
        objective { verify aWordPressThemeIsBuiltLintedAndPackedFromItsLockFile; }
    }

    verification def test_a_wordpress_theme_is_built_linted_and_packed_from_its_lock_file_detects_violation {
        subject publisher : Publisher;
        objective { verify aWordPressThemeIsBuiltLintedAndPackedFromItsLockFile; }
    }
}
