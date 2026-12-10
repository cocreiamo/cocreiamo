"""The ts_project Gazelle writes for every TypeScript package (`# gazelle:map_kind` of the root BUILD.bazel).

Node strips the types at run time, so tsconfig.json sets `noEmit`: no JavaScript is ever written. But a ts_project
that emits nothing gives no types to the packages that import it, and giving them the sources instead makes tsc
fail on an imported file outside the importer's rootDir (which rules_ts sets to the package). So in Bazel each
package emits only its declarations: tsc type-checks it, and the importers resolve `./x.ts` to the `x.d.ts`
written beside it in the output tree.
"""

load("@aspect_rules_ts//ts:defs.bzl", _ts_project = "ts_project")

def ts_project(name, no_emit = True, **kwargs):
    """Type-checks the sources (the test `<name>_typecheck_test`) and offers their declarations to the importers.

    Args:
        name: the name Gazelle gives the sources of the package (`tools`, `core`) or its tests (`<name>_tests`).
        no_emit: the `noEmit` of tsconfig.json, which Gazelle reflects; overridden here by the declarations.
        **kwargs: the attributes Gazelle writes (`srcs`, `deps`, `tsconfig`, ...).
    """
    if not no_emit:
        fail("%s: the tsconfig.json of the monorepo sets noEmit; Node runs the sources" % name)
    _ts_project(
        name = name,
        declaration = True,
        emit_declaration_only = True,
        # The command line wins over tsconfig.json, which keeps noEmit for editors and for a tsc of the machine.
        args = ["--noEmit", "false", "--declaration", "--emitDeclarationOnly"],
        # The validation compares these attributes with tsconfig.json, which says noEmit on purpose.
        validate = False,
        **kwargs
    )
