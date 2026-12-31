#pragma once

#include <google/protobuf/io/coded_stream.h>
#include <google/protobuf/io/zero_copy_stream_impl_lite.h>
#include <google/protobuf/wire_format_lite.h>

#include <cstdint>
#include <memory>
#include <string>

#include "bapel/core_impl.h"
#include "bapel/region_runtime.h"

namespace modules::protobuf_wire {

using ::google::protobuf::internal::WireFormatLite;
using ::google::protobuf::io::CodedInputStream;
using ::google::protobuf::io::CodedOutputStream;
using ::google::protobuf::io::StringOutputStream;

struct WireWriter {
  std::shared_ptr<std::string> buf;
};

struct WireReaderImpl {
  std::string data;
  CodedInputStream cis;

  explicit WireReaderImpl(std::string_view sv)
      : data(sv.data(), sv.size()),
        cis(reinterpret_cast<const uint8_t*>(data.data()), static_cast<int>(data.size())) {}
};

struct WireReader {
  std::shared_ptr<WireReaderImpl> impl;
};

namespace inherents {

struct WireWriter {
  static ::modules::protobuf_wire::WireWriter mk(bapel::Region* /*reg*/) {
    return ::modules::protobuf_wire::WireWriter{std::make_shared<std::string>()};
  }

  static void write_varint(
      ::modules::bapel_core::Ptr<::modules::protobuf_wire::WireWriter> self,
      int32_t field_num,
      int64_t val) {
    StringOutputStream sos(self->buf.get());
    CodedOutputStream cos(&sos);
    cos.WriteTag(WireFormatLite::MakeTag(field_num, WireFormatLite::WIRETYPE_VARINT));
    cos.WriteVarint64(static_cast<uint64_t>(val));
  }

  static void write_i32(
      ::modules::bapel_core::Ptr<::modules::protobuf_wire::WireWriter> self,
      int32_t field_num,
      int32_t val) {
    write_varint(self, field_num, static_cast<int64_t>(val));
  }

  static void write_bool(
      ::modules::bapel_core::Ptr<::modules::protobuf_wire::WireWriter> self,
      int32_t field_num,
      bool val) {
    write_varint(self, field_num, val ? 1 : 0);
  }

  static void write_string(
      ::modules::bapel_core::Ptr<::modules::protobuf_wire::WireWriter> self,
      int32_t field_num,
      ::modules::bapel_core::String val) {
    std::string_view sv = val.view();
    StringOutputStream sos(self->buf.get());
    CodedOutputStream cos(&sos);
    cos.WriteTag(WireFormatLite::MakeTag(field_num, WireFormatLite::WIRETYPE_LENGTH_DELIMITED));
    cos.WriteVarint32(static_cast<uint32_t>(sv.size()));
    cos.WriteRaw(sv.data(), static_cast<int>(sv.size()));
  }

  static ::modules::bapel_core::String finish(
      ::modules::bapel_core::Ptr<::modules::protobuf_wire::WireWriter> self,
      bapel::Region* reg) {
    return reg->copy_string(*self->buf);
  }
};

struct WireReader {
  static ::modules::protobuf_wire::WireReader mk(::modules::bapel_core::String bytes) {
    return ::modules::protobuf_wire::WireReader{
        std::make_shared<WireReaderImpl>(bytes.view())};
  }

  static int32_t read_tag(
      ::modules::bapel_core::Ptr<::modules::protobuf_wire::WireReader> self) {
    return static_cast<int32_t>(self->impl->cis.ReadTag());
  }

  static int64_t read_varint(
      ::modules::bapel_core::Ptr<::modules::protobuf_wire::WireReader> self) {
    uint64_t v = 0;
    self->impl->cis.ReadVarint64(&v);
    return static_cast<int64_t>(v);
  }

  static int32_t read_i32(
      ::modules::bapel_core::Ptr<::modules::protobuf_wire::WireReader> self) {
    return static_cast<int32_t>(read_varint(self));
  }

  static bool read_bool(
      ::modules::bapel_core::Ptr<::modules::protobuf_wire::WireReader> self) {
    return read_varint(self) != 0;
  }

  static ::modules::bapel_core::String read_string(
      ::modules::bapel_core::Ptr<::modules::protobuf_wire::WireReader> self,
      bapel::Region* reg) {
    uint32_t len = 0;
    if (!self->impl->cis.ReadVarint32(&len)) {
      return reg->copy_string("");
    }
    std::string tmp;
    if (!self->impl->cis.ReadString(&tmp, static_cast<int>(len))) {
      return reg->copy_string("");
    }
    return reg->copy_string(tmp);
  }

  static bool skip_field(
      ::modules::bapel_core::Ptr<::modules::protobuf_wire::WireReader> self,
      int32_t tag) {
    return WireFormatLite::SkipField(&self->impl->cis, static_cast<uint32_t>(tag));
  }
};

}  // namespace inherents

inline int32_t wire_tag_field_number(int32_t tag) {
  return WireFormatLite::GetTagFieldNumber(static_cast<uint32_t>(tag));
}

}  // namespace modules::protobuf_wire
