"""Bazel rules for compiling Bapel modules to C++ via `bpl cc`."""

load("@rules_cc//cc:defs.bzl", "cc_binary", "cc_library", "cc_test")

BapelInfo = provider(
    doc = "Transitive Bapel module sources for `bpl cc --dep-map`.",
    fields = {
        "module_name": "Bapel module name (e.g. 'bapel.core').",
        "entries": "depset of 'module_name=exec_path' strings for all transitive modules.",
        "files": "depset of all transitive .bpl source Files.",
    },
)

def _bapel_codegen_impl(ctx):
    mod_name = ctx.attr.module_name
    mod_rel = mod_name.replace(".", "/")
    out_h = ctx.actions.declare_file(mod_rel + ".h")
    out_cc = ctx.actions.declare_file(mod_rel + ".cc")
    dep_map = ctx.actions.declare_file(ctx.label.name + ".depmap")

    transitive_entries = []
    transitive_files = []
    for d in ctx.attr.deps:
        info = d[BapelInfo]
        transitive_entries.append(info.entries)
        transitive_files.append(info.files)

    all_entries = depset(
        direct = [mod_name + "=" + ctx.file.src.path],
        transitive = transitive_entries,
    )
    all_files = depset(
        direct = [ctx.file.src] + ctx.files.impl_srcs,
        transitive = transitive_files,
    )

    ctx.actions.write(
        output = dep_map,
        content = "\n".join(all_entries.to_list()) + "\n",
    )

    out_base = out_h.path[:-2]  # strip ".h"
    compiler = ctx.toolchains[Label("//:bapel_toolchain_type")].compiler
    ctx.actions.run(
        executable = compiler,
        arguments = [
            "cc",
            "--dep-map",
            dep_map.path,
            "-o",
            out_base,
            ctx.file.src.path,
        ],
        inputs = depset(direct = [dep_map], transitive = [all_files]),
        outputs = [out_h, out_cc],
        mnemonic = "BapelCodegen",
        progress_message = "Compiling Bapel module %s" % mod_name,
    )

    return [
        DefaultInfo(files = depset([out_h, out_cc])),
        OutputGroupInfo(
            h = depset([out_h]),
            cc = depset([out_cc]),
        ),
        BapelInfo(
            module_name = mod_name,
            entries = all_entries,
            files = all_files,
        ),
    ]

_bapel_codegen = rule(
    implementation = _bapel_codegen_impl,
    attrs = {
        "module_name": attr.string(mandatory = True),
        "src": attr.label(allow_single_file = [".bpl"], mandatory = True),
        "impl_srcs": attr.label_list(allow_files = [".bpl"]),
        "deps": attr.label_list(providers = [BapelInfo]),
    },
    toolchains = [Label("//:bapel_toolchain_type")],
)

_CORE_DEP = str(Label("//:bapel_core"))

def _with_prelude(module_name, deps):
    if module_name == "bapel.core":
        return deps
    for d in deps:
        if d.endswith(":bapel_core") or d == "bapel_core":
            return deps
    return list(deps) + [_CORE_DEP]

def _bpl_dep(label):
    return label + ".bpl"

def bapel_library(
        name,
        module_name,
        src,
        impl_srcs = [],
        cc_srcs = [],
        hdrs = [],
        deps = [],
        copts = [],
        linkopts = [],
        visibility = None):
    """Compiles a Bapel module into a C++ library."""
    deps = _with_prelude(module_name, deps)
    codegen_name = name + ".bpl"
    _bapel_codegen(
        name = codegen_name,
        module_name = module_name,
        src = src,
        impl_srcs = impl_srcs,
        deps = [_bpl_dep(d) for d in deps],
        visibility = visibility,
    )
    native.filegroup(
        name = name + ".h",
        srcs = [":" + codegen_name],
        output_group = "h",
    )
    native.filegroup(
        name = name + ".cc",
        srcs = [":" + codegen_name],
        output_group = "cc",
    )
    cc_library(
        name = name,
        srcs = [":" + name + ".cc"] + cc_srcs,
        hdrs = [":" + name + ".h"] + hdrs,
        copts = ["-std=c++20"] + copts,
        linkopts = linkopts,
        deps = deps,
        visibility = visibility,
    )

def bapel_binary(
        name,
        module_name,
        src,
        impl_srcs = [],
        cc_srcs = [],
        hdrs = [],
        deps = [],
        copts = [],
        linkopts = [],
        visibility = None):
    """Compiles a Bapel module with `pub fn main` into a native executable."""
    deps = _with_prelude(module_name, deps)
    codegen_name = name + ".bpl"
    _bapel_codegen(
        name = codegen_name,
        module_name = module_name,
        src = src,
        impl_srcs = impl_srcs,
        deps = [_bpl_dep(d) for d in deps],
    )
    native.filegroup(
        name = name + ".h",
        srcs = [":" + codegen_name],
        output_group = "h",
    )
    native.filegroup(
        name = name + ".cc",
        srcs = [":" + codegen_name],
        output_group = "cc",
    )
    cc_binary(
        name = name,
        srcs = [":" + name + ".cc", ":" + name + ".h"] + cc_srcs + hdrs,
        copts = ["-std=c++20"] + copts,
        linkopts = linkopts,
        deps = deps,
        visibility = visibility,
    )

def bapel_test(
        name,
        module_name,
        src,
        impl_srcs = [],
        cc_srcs = [],
        hdrs = [],
        deps = [],
        copts = [],
        linkopts = [],
        data = []):
    """Compiles a Bapel `*_test.bpl` module into a Bazel test target."""
    deps = _with_prelude(module_name, deps)
    codegen_name = name + ".bpl"
    _bapel_codegen(
        name = codegen_name,
        module_name = module_name,
        src = src,
        impl_srcs = impl_srcs,
        deps = [_bpl_dep(d) for d in deps],
    )
    native.filegroup(
        name = name + ".h",
        srcs = [":" + codegen_name],
        output_group = "h",
    )
    native.filegroup(
        name = name + ".cc",
        srcs = [":" + codegen_name],
        output_group = "cc",
    )
    cc_test(
        name = name,
        srcs = [":" + name + ".cc", ":" + name + ".h"] + cc_srcs + hdrs,
        copts = ["-std=c++20"] + copts,
        linkopts = linkopts,
        deps = deps,
        data = data,
    )
