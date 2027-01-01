"""Bzlmod module extension for downloading prebuilt Bapel compiler toolchains."""

load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_file")
load("//:bapel/versions.bzl", "BAPEL_VERSIONS", "PLATFORMS")

def _bapel_toolchains_repo_impl(rctx):
    lines = [
        'load("@bapel//:bapel/toolchain.bzl", "bapel_toolchain")',
        "",
    ]
    for platform in rctx.attr.platforms:
        constraints = PLATFORMS[platform]
        constraint_str = ", ".join(['"%s"' % c for c in constraints])
        lines.append("""\
bapel_toolchain(
    name = "bapel_{platform}_impl",
    compiler = "@bapel_compiler_{platform}//file",
)

toolchain(
    name = "bapel_{platform}",
    exec_compatible_with = [{constraints}],
    toolchain = ":bapel_{platform}_impl",
    toolchain_type = "@bapel//:bapel_toolchain_type",
)
""".format(platform = platform, constraints = constraint_str))

    rctx.file("BUILD.bazel", "\n".join(lines))

_bapel_toolchains_repo = repository_rule(
    implementation = _bapel_toolchains_repo_impl,
    attrs = {
        "platforms": attr.string_list(),
    },
)

_download_tag = tag_class(
    attrs = {
        "version": attr.string(mandatory = True),
    },
)

def _bapel_toolchains_ext_impl(mctx):
    version = None
    for mod in mctx.modules:
        for tag in mod.tags.download:
            if version == None or mod.is_root:
                version = tag.version

    platforms = []
    if version != None and version in BAPEL_VERSIONS:
        release = BAPEL_VERSIONS[version]
        for platform, info in release.items():
            if platform not in PLATFORMS:
                fail("Unsupported Bapel platform: %s" % platform)
            http_file(
                name = "bapel_compiler_%s" % platform,
                urls = [info["url"]],
                sha256 = info["sha256"],
                executable = True,
            )
            platforms.append(platform)

    _bapel_toolchains_repo(
        name = "bapel_toolchains",
        platforms = platforms,
    )

bapel_toolchains = module_extension(
    implementation = _bapel_toolchains_ext_impl,
    tag_classes = {
        "download": _download_tag,
    },
)
