"""The SysML v2 pilot as Bazel rules: a test that validates the model of a folder and an action that exports it to JSON."""

load("@bazel_skylib//rules:build_test.bzl", "build_test")

def _check_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    args = ctx.actions.args()
    args.add("--shell", ctx.executable._shell)
    args.add("--library", ctx.file._library)
    args.add("--out", out)
    args.add_all(ctx.files.srcs)
    ctx.actions.run(
        executable = ctx.executable._tool,
        tools = [ctx.attr._shell[DefaultInfo].files_to_run],
        inputs = ctx.files.srcs + [ctx.file._library],
        outputs = [out],
        arguments = [args],
        env = {"BAZEL_BINDIR": "."},
        mnemonic = "SysmlCheck",
        progress_message = "Checking the model of %s" % ctx.label.package,
    )
    return [DefaultInfo(files = depset([out]))]

_model_check = rule(
    implementation = _check_impl,
    doc = "The pilot reads the files in order, each a cell of its own; the action fails on an ERROR: or a WARNING:.",
    attrs = {
        "srcs": attr.label_list(allow_files = [".sysml"], doc = "The files of the model, in the order they are loaded."),
        "_shell": attr.label(default = "@sysml_pilot//:shell", executable = True, cfg = "exec"),
        "_library": attr.label(default = "@sysml_pilot//:library.tar", allow_single_file = True),
        "_tool": attr.label(default = "//shared/tools:sysml_check_tool", executable = True, cfg = "exec"),
    },
)

def model_check(name = "model_check", first = [], srcs = [], **kwargs):
    """Declares the test that fails when the pilot reports an ERROR: or a WARNING: on the model.

    Args:
        name: the name of the test.
        first: the files every other file imports, in the order they are loaded.
        srcs: the files of the model; those in `first` are not loaded twice.
        **kwargs: passed to the test.
    """
    files = first + [file for file in srcs if file not in first]
    _model_check(name = name + "_run", srcs = files)
    build_test(name = name, targets = [":" + name + "_run"], **kwargs)

def _export_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".json")
    prefix = ctx.label.package + "/"
    args = ctx.actions.args()
    args.add("--exporter", ctx.executable._exporter)
    args.add("--library", ctx.file._library)
    args.add("--out", out)
    for file in ctx.files.srcs:
        destination = file.short_path.removeprefix(prefix) if file.short_path.startswith(prefix) else file.basename
        args.add("%s=%s" % (file.path, destination))
    ctx.actions.run(
        executable = ctx.executable._tool,
        tools = [ctx.attr._exporter[DefaultInfo].files_to_run],
        inputs = ctx.files.srcs + [ctx.file._library],
        outputs = [out],
        arguments = [args],
        env = {"BAZEL_BINDIR": "."},
        mnemonic = "SysmlExport",
        progress_message = "Exporting the model of %s to JSON" % ctx.label.package,
    )
    return [DefaultInfo(files = depset([out]))]

model_export = rule(
    implementation = _export_impl,
    doc = "The JSON export of a model: every file in srcs, at the path it has in its folder (a file of another folder at its base name), read as one model.",
    attrs = {
        "srcs": attr.label_list(allow_files = [".sysml"], doc = "The files of the model."),
        "_exporter": attr.label(default = "@sysml_pilot//:to_json", executable = True, cfg = "exec"),
        "_library": attr.label(default = "@sysml_pilot//:library.tar", allow_single_file = True),
        "_tool": attr.label(default = "//shared/tools:sysml_export", executable = True, cfg = "exec"),
    },
)
