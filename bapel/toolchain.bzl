"""Bazel toolchain rule for the Bapel compiler."""

def _bapel_toolchain_impl(ctx):
    return [
        platform_common.ToolchainInfo(
            compiler = ctx.executable.compiler,
        ),
    ]

bapel_toolchain = rule(
    implementation = _bapel_toolchain_impl,
    attrs = {
        "compiler": attr.label(
            allow_single_file = True,
            executable = True,
            cfg = "exec",
            mandatory = True,
        ),
    },
)
