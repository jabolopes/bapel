"""Bazel rule for generating and compiling Bapel code from .proto files."""

load("@bapel//:bapel/rules.bzl", "bapel_library")

def _bapel_proto_gen_impl(ctx):
    proto = ctx.file.proto
    mod_name = ctx.attr.module_name
    out_bpl = ctx.actions.declare_file(proto.basename[:-len(".proto")] + "_pb.bpl")
    out_dir = out_bpl.dirname

    ctx.actions.run_shell(
        inputs = [proto],
        tools = [ctx.executable._plugin],
        outputs = [out_bpl],
        command = 'protoc --plugin=protoc-gen-bapel="$1" --bapel_opt="module=$2" --bapel_out="$3" -I"$4" "$5"',
        arguments = [
            ctx.executable._plugin.path,
            mod_name,
            out_dir,
            proto.dirname if proto.dirname else ".",
            proto.basename,
        ],
        mnemonic = "BapelProtoGen",
        progress_message = "Generating Bapel protobuf module %s" % mod_name,
    )
    return [DefaultInfo(files = depset([out_bpl]))]

_bapel_proto_gen = rule(
    implementation = _bapel_proto_gen_impl,
    attrs = {
        "module_name": attr.string(mandatory = True),
        "proto": attr.label(allow_single_file = [".proto"], mandatory = True),
        "_plugin": attr.label(
            default = Label("//tools:protoc_gen_bapel"),
            executable = True,
            cfg = "exec",
        ),
    },
)

def bapel_proto_library(
        name,
        module_name,
        proto,
        deps = [],
        visibility = None):
    """Generates a Bapel module from a .proto file and compiles it as a bapel_library."""
    gen_name = name + "_proto_gen"
    _bapel_proto_gen(
        name = gen_name,
        module_name = module_name,
        proto = proto,
    )
    base_deps = [
        "@bapel//:bapel_core",
        "@bapel//:bapel_region",
        "@protobuf//:protobuf_wire",
    ]
    all_deps = base_deps + [d for d in deps if d not in base_deps]
    bapel_library(
        name = name,
        module_name = module_name,
        src = ":" + gen_name,
        deps = all_deps,
        visibility = visibility,
    )
