#include <google/protobuf/compiler/code_generator.h>
#include <google/protobuf/compiler/plugin.h>
#include <google/protobuf/descriptor.h>
#include <google/protobuf/io/printer.h>
#include <google/protobuf/io/zero_copy_stream.h>

#include <memory>
#include <string>

namespace {

using ::google::protobuf::Descriptor;
using ::google::protobuf::FieldDescriptor;
using ::google::protobuf::FileDescriptor;
using ::google::protobuf::MethodDescriptor;
using ::google::protobuf::ServiceDescriptor;
using ::google::protobuf::compiler::CodeGenerator;
using ::google::protobuf::compiler::GeneratorContext;
using ::google::protobuf::io::Printer;
using ::google::protobuf::io::ZeroCopyOutputStream;

std::string strip_proto_ext(const std::string& filename) {
  const std::string ext = ".proto";
  if (filename.size() >= ext.size() &&
      filename.compare(filename.size() - ext.size(), ext.size(), ext) == 0) {
    return filename.substr(0, filename.size() - ext.size());
  }
  return filename;
}

std::string path_to_module(const std::string& base_path) {
  std::string mod = base_path + "_pb";
  for (char& c : mod) {
    if (c == '/') c = '.';
  }
  return mod;
}

std::string bapel_field_type(const FieldDescriptor* f) {
  std::string base;
  switch (f->type()) {
    case FieldDescriptor::TYPE_STRING:
    case FieldDescriptor::TYPE_BYTES:
      base = "String 'r";
      break;
    case FieldDescriptor::TYPE_INT64:
    case FieldDescriptor::TYPE_UINT64:
      base = "i64";
      break;
    case FieldDescriptor::TYPE_INT32:
    case FieldDescriptor::TYPE_UINT32:
      base = "i32";
      break;
    case FieldDescriptor::TYPE_BOOL:
      base = "bool";
      break;
    case FieldDescriptor::TYPE_MESSAGE:
      base = f->message_type()->name() + " 'r";
      break;
    default:
      base = "i64";
      break;
  }
  if (f->is_repeated()) {
    if (base.find(' ') != std::string::npos) {
      return "Vec 'r (" + base + ")";
    }
    return "Vec 'r " + base;
  }
  return base;
}

std::string bapel_default_value(const FieldDescriptor* f) {
  if (f->is_repeated()) {
    return "Vec.mk reg";
  }
  switch (f->type()) {
    case FieldDescriptor::TYPE_STRING:
    case FieldDescriptor::TYPE_BYTES:
      return "\"\".clone_into reg";
    case FieldDescriptor::TYPE_INT64:
    case FieldDescriptor::TYPE_UINT64:
    case FieldDescriptor::TYPE_INT32:
    case FieldDescriptor::TYPE_UINT32:
      return "0";
    case FieldDescriptor::TYPE_BOOL:
      return "false";
    case FieldDescriptor::TYPE_MESSAGE:
      return f->message_type()->name() + ".decode (reg, \"\")";
    default:
      return "0";
  }
}

void emit_encode_single(Printer& p, const FieldDescriptor* f, const std::string& expr, bool check_default) {
  std::string num = std::to_string(f->number());
  switch (f->type()) {
    case FieldDescriptor::TYPE_STRING:
    case FieldDescriptor::TYPE_BYTES:
      if (check_default) {
        p.Print("    if $e$.size () > 0 { w.write_string ($n$, $e$); }\n", "e", expr, "n", num);
      } else {
        p.Print("      w.write_string ($n$, $e$);\n", "e", expr, "n", num);
      }
      break;
    case FieldDescriptor::TYPE_INT64:
    case FieldDescriptor::TYPE_UINT64:
      if (check_default) {
        p.Print("    if $e$ != 0 { w.write_varint ($n$, $e$); }\n", "e", expr, "n", num);
      } else {
        p.Print("      w.write_varint ($n$, $e$);\n", "e", expr, "n", num);
      }
      break;
    case FieldDescriptor::TYPE_INT32:
    case FieldDescriptor::TYPE_UINT32:
      if (check_default) {
        p.Print("    if $e$ != 0 { w.write_i32 ($n$, $e$); }\n", "e", expr, "n", num);
      } else {
        p.Print("      w.write_i32 ($n$, $e$);\n", "e", expr, "n", num);
      }
      break;
    case FieldDescriptor::TYPE_BOOL:
      if (check_default) {
        p.Print("    if $e$ { w.write_bool ($n$, $e$); }\n", "e", expr, "n", num);
      } else {
        p.Print("      w.write_bool ($n$, $e$);\n", "e", expr, "n", num);
      }
      break;
    case FieldDescriptor::TYPE_MESSAGE:
      if (check_default) {
        p.Print("    let sub_$n$ = $e$.encode reg;\n", "n", num, "e", expr);
        p.Print("    if sub_$n$.size () > 0 { w.write_string ($n$, sub_$n$); }\n", "n", num);
      } else {
        p.Print("      let sub_$n$ = $e$.encode reg;\n", "n", num, "e", expr);
        p.Print("      w.write_string ($n$, sub_$n$);\n", "n", num);
      }
      break;
    default:
      break;
  }
}

std::string decode_expr(const FieldDescriptor* f) {
  switch (f->type()) {
    case FieldDescriptor::TYPE_STRING:
    case FieldDescriptor::TYPE_BYTES:
      return "r.read_string reg";
    case FieldDescriptor::TYPE_INT64:
    case FieldDescriptor::TYPE_UINT64:
      return "r.read_varint ()";
    case FieldDescriptor::TYPE_INT32:
    case FieldDescriptor::TYPE_UINT32:
      return "r.read_i32 ()";
    case FieldDescriptor::TYPE_BOOL:
      return "r.read_bool ()";
    case FieldDescriptor::TYPE_MESSAGE:
      return f->message_type()->name() + ".decode (reg, r.read_string reg)";
    default:
      return "r.read_varint ()";
  }
}

void emit_message(Printer& p, const Descriptor* msg) {
  p.Print("pub type $name$ ['r: Region] = struct {\n", "name", msg->name());
  if (msg->field_count() == 0) {
    p.Print("  _empty: i32\n");
  } else {
    for (int i = 0; i < msg->field_count(); ++i) {
      const FieldDescriptor* f = msg->field(i);
      std::string comma = (i + 1 < msg->field_count()) ? "," : "";
      p.Print("  $fname$: $ftype$$comma$\n", "fname", f->name(), "ftype", bapel_field_type(f), "comma", comma);
    }
  }
  p.Print("}\n\n");

  p.Print("impl ['r: Region] ($name$ 'r) {\n", "name", msg->name());

  // encode
  p.Print("  fn encode ['o: Region] (self: &Self, reg: RegionHandle 'o) -> String 'o {\n");
  p.Print("    let w = WireWriter.mk reg;\n");
  for (int i = 0; i < msg->field_count(); ++i) {
    const FieldDescriptor* f = msg->field(i);
    if (f->is_repeated()) {
      p.Print("    let i_$n$: i64 = 0;\n", "n", std::to_string(f->number()));
      p.Print("    for i_$n$ < self.$f$.size () {\n", "n", std::to_string(f->number()), "f", f->name());
      emit_encode_single(p, f, "self." + f->name() + ".get i_" + std::to_string(f->number()), false);
      p.Print("      i_$n$ <- i_$n$ + 1;\n", "n", std::to_string(f->number()));
      p.Print("    }\n");
    } else {
      emit_encode_single(p, f, "self." + f->name(), true);
    }
  }
  p.Print("    w.finish reg\n");
  p.Print("  }\n\n");

  // decode
  p.Print("  fn decode(reg: RegionHandle 'r, bytes: String) -> $name$ 'r {\n", "name", msg->name());
  for (int i = 0; i < msg->field_count(); ++i) {
    const FieldDescriptor* f = msg->field(i);
    p.Print("    let $f$ = $def$;\n", "f", f->name(), "def", bapel_default_value(f));
  }
  p.Print("    let r = WireReader.mk bytes;\n");
  p.Print("    let tag = r.read_tag ();\n");
  p.Print("    for tag != 0 {\n");
  p.Print("      let fnum = wire_tag_field_number tag;\n");
  if (msg->field_count() == 0) {
    p.Print("      r.skip_field tag;\n");
  } else {
    for (int i = 0; i < msg->field_count(); ++i) {
      const FieldDescriptor* f = msg->field(i);
      std::string kw = (i == 0) ? "if" : "else if";
      p.Print("      $kw$ fnum == $n$ {\n", "kw", kw, "n", std::to_string(f->number()));
      if (f->is_repeated()) {
        p.Print("        $f$.push ($expr$);\n", "f", f->name(), "expr", decode_expr(f));
      } else {
        p.Print("        $f$ <- $expr$;\n", "f", f->name(), "expr", decode_expr(f));
      }
      p.Print("      }\n");
    }
    p.Print("      else {\n");
    p.Print("        r.skip_field tag;\n");
    p.Print("      }\n");
  }
  p.Print("      tag <- r.read_tag ();\n");
  p.Print("    }\n");
  p.Print("    struct $name$ {\n", "name", msg->name());
  if (msg->field_count() == 0) {
    p.Print("      _empty = 0\n");
  } else {
    for (int i = 0; i < msg->field_count(); ++i) {
      const FieldDescriptor* f = msg->field(i);
      std::string comma = (i + 1 < msg->field_count()) ? "," : "";
      p.Print("      $f$ = $f$$comma$\n", "f", f->name(), "comma", comma);
    }
  }
  p.Print("    }\n");
  p.Print("  }\n");
  p.Print("}\n\n");
}

void emit_service(Printer& p, const ServiceDescriptor* svc) {
  const std::string& svc_name = svc->name();
  for (int i = 0; i < svc->method_count(); ++i) {
    const MethodDescriptor* m = svc->method(i);
    if (m->client_streaming() || m->server_streaming()) continue;
    const std::string& m_name = m->name();
    std::string path = "/" + svc->full_name() + "/" + m_name;
    std::string req = m->input_type()->name();
    std::string resp = m->output_type()->name();

    p.Print(
        "pub fn $svc$_register_$m$(\n"
        "  server: &GrpcServer,\n"
        "  handler: forall ['c: Region] UnaryCall 'c ($req$ 'c) -> (i32, $resp$ 'c)\n"
        ") -> () {\n"
        "  server.register_unary (\"$path$\", fn [handler] (reg, raw_req) {\n"
        "    let req = $req$.decode (reg, raw_req);\n"
        "    let call = struct UnaryCall { reg = reg, req = req };\n"
        "    let (code, resp) = handler call;\n"
        "    (code, resp.encode reg)\n"
        "  });\n"
        "}\n\n",
        "svc", svc_name, "m", m_name, "req", req, "resp", resp, "path", path);

    p.Print(
        "pub fn $svc$_$m$ ['r: Region] (\n"
        "  reg: RegionHandle 'r,\n"
        "  addr: String,\n"
        "  req: &$req$\n"
        ") -> (i32, $resp$ 'r) {\n"
        "  let raw_req = req.encode reg;\n"
        "  let (code, raw_resp) = grpc_call_unary (reg, addr, \"$path$\", raw_req);\n"
        "  (code, $resp$.decode (reg, raw_resp))\n"
        "}\n\n",
        "svc", svc_name, "m", m_name, "req", req, "resp", resp, "path", path);
  }
}

class BapelCodeGenerator : public CodeGenerator {
 public:
  bool Generate(const FileDescriptor* file, const std::string& parameter,
                GeneratorContext* context, std::string* /*error*/) const override {
    std::string base = strip_proto_ext(file->name());
    std::string out_file = base + "_pb.bpl";
    std::string mod_name = path_to_module(base);
    if (parameter.rfind("module=", 0) == 0 && parameter.size() > 7) {
      mod_name = parameter.substr(7);
    }

    std::unique_ptr<ZeroCopyOutputStream> output(context->Open(out_file));
    Printer p(output.get(), '$');

    p.Print("// Generated by protoc-gen-bapel from $src$. DO NOT EDIT.\n", "src", file->name());
    p.Print("module $mod$\n\n", "mod", mod_name);
    p.Print("imports {\n");
    p.Print("  bapel.core\n");
    p.Print("  bapel.region\n");
    p.Print("  protobuf.wire\n");
    if (file->service_count() > 0) {
      p.Print("  grpc.grpc\n");
    }
    p.Print("}\n\n");

    for (int i = 0; i < file->message_type_count(); ++i) {
      emit_message(p, file->message_type(i));
    }
    for (int i = 0; i < file->service_count(); ++i) {
      emit_service(p, file->service(i));
    }
    return true;
  }
};

}  // namespace

int main(int argc, char* argv[]) {
  BapelCodeGenerator generator;
  return google::protobuf::compiler::PluginMain(argc, argv, &generator);
}
