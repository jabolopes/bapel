#pragma once

#include <grpcpp/generic/async_generic_service.h>
#include <grpcpp/generic/generic_stub.h>
#include <grpcpp/grpcpp.h>

#include <atomic>
#include <functional>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <tuple>
#include <unordered_map>
#include <vector>

#include "bapel/core_impl.h"
#include "bapel/region_runtime.h"

namespace modules::grpc_grpc {

namespace internal_grpc {

using UnaryHandler = std::function<std::tuple<int32_t, ::modules::bapel_core::String>(
    bapel::Region*, ::modules::bapel_core::String)>;

inline std::string byte_buffer_to_std_string(const grpc::ByteBuffer& buf) {
  std::vector<grpc::Slice> slices;
  buf.Dump(&slices);
  std::string out;
  size_t total = 0;
  for (const auto& s : slices) total += s.size();
  out.reserve(total);
  for (const auto& s : slices) {
    out.append(reinterpret_cast<const char*>(s.begin()), s.size());
  }
  return out;
}

inline grpc::ByteBuffer std_string_to_byte_buffer(std::string_view sv) {
  grpc::Slice slice(sv.data(), sv.size());
  return grpc::ByteBuffer(&slice, 1);
}

struct ServerImpl {
  std::string addr;
  std::unordered_map<std::string, UnaryHandler> handlers;
  grpc::AsyncGenericService service;
  std::unique_ptr<grpc::ServerCompletionQueue> cq;
  std::unique_ptr<grpc::Server> server;
  std::thread poll_thread;
  std::atomic<bool> started{false};
  std::atomic<bool> stopped{false};

  struct CallData {
    ServerImpl* parent;
    grpc::GenericServerContext ctx;
    grpc::GenericServerAsyncReaderWriter stream;
    grpc::ByteBuffer req_buf;
    grpc::ByteBuffer resp_buf;
    enum State { CREATE, READ, FINISH } state = CREATE;

    explicit CallData(ServerImpl* p) : parent(p), stream(&ctx) {
      parent->service.RequestCall(&ctx, &stream, parent->cq.get(), parent->cq.get(), this);
    }

    void proceed(bool ok) {
      if (state == CREATE) {
        if (!ok) {
          delete this;
          return;
        }
        new CallData(parent);
        state = READ;
        stream.Read(&req_buf, this);
      } else if (state == READ) {
        if (!ok) {
          delete this;
          return;
        }
        std::string method = ctx.method();
        auto it = parent->handlers.find(method);
        if (it == parent->handlers.end()) {
          state = FINISH;
          stream.Finish(grpc::Status(grpc::StatusCode::UNIMPLEMENTED, "unknown method"), this);
          return;
        }
        std::string req_str = byte_buffer_to_std_string(req_buf);
        // Fresh per-RPC arena region!
        std::pmr::monotonic_buffer_resource rpc_pool(std::pmr::new_delete_resource());
        bapel::Region rpc_reg(&rpc_pool, false, "grpc_rpc");
        ::modules::bapel_core::String bpl_req = rpc_reg.copy_string(req_str);
        auto [status_code, bpl_resp] = it->second(&rpc_reg, bpl_req);
        resp_buf = std_string_to_byte_buffer(bpl_resp.sv);
        grpc::Status st(static_cast<grpc::StatusCode>(status_code), "");
        state = FINISH;
        stream.WriteAndFinish(resp_buf, grpc::WriteOptions(), st, this);
      } else {
        delete this;
      }
    }
  };

  explicit ServerImpl(std::string a) : addr(std::move(a)) {}

  ~ServerImpl() { shutdown(); }

  int64_t start() {
    grpc::ServerBuilder builder;
    int selected_port = 0;
    builder.AddListeningPort(addr, grpc::InsecureServerCredentials(), &selected_port);
    builder.RegisterAsyncGenericService(&service);
    cq = builder.AddCompletionQueue();
    server = builder.BuildAndStart();
    if (!server) return -1;
    started.store(true);
    new CallData(this);
    poll_thread = std::thread([this]() {
      void* tag = nullptr;
      bool ok = false;
      while (cq->Next(&tag, &ok)) {
        static_cast<CallData*>(tag)->proceed(ok);
      }
    });
    return static_cast<int64_t>(selected_port);
  }

  void wait() {
    if (server) server->Wait();
  }

  void shutdown() {
    bool expected = false;
    if (!stopped.compare_exchange_strong(expected, true)) return;
    if (server) server->Shutdown();
    if (cq) cq->Shutdown();
    if (poll_thread.joinable()) poll_thread.join();
  }
};

}  // namespace internal_grpc

struct GrpcServer {
  internal_grpc::ServerImpl* impl;
};

namespace inherents {

struct GrpcServer {
  static inline ::modules::grpc_grpc::GrpcServer mk(
      bapel::Region* reg, ::modules::bapel_core::String addr) {
    auto* impl = new internal_grpc::ServerImpl(std::string(addr.sv));
    reg->defer([impl]() { delete impl; });
    return ::modules::grpc_grpc::GrpcServer{impl};
  }

  static inline std::monostate register_unary(
      ::modules::grpc_grpc::GrpcServer* self,
      ::modules::bapel_core::String method,
      internal_grpc::UnaryHandler handler) {
    self->impl->handlers[std::string(method.sv)] = std::move(handler);
    return std::monostate{};
  }

  static inline int64_t start(::modules::grpc_grpc::GrpcServer* self) {
    return self->impl->start();
  }

  static inline std::monostate wait(::modules::grpc_grpc::GrpcServer* self) {
    self->impl->wait();
    return std::monostate{};
  }

  static inline std::monostate shutdown(::modules::grpc_grpc::GrpcServer* self) {
    self->impl->shutdown();
    return std::monostate{};
  }
};

}  // namespace inherents

inline std::tuple<int32_t, ::modules::bapel_core::String> grpc_call_unary(
    bapel::Region* reg,
    ::modules::bapel_core::String addr,
    ::modules::bapel_core::String method,
    ::modules::bapel_core::String payload) {
  auto channel = grpc::CreateChannel(std::string(addr.sv), grpc::InsecureChannelCredentials());
  grpc::GenericStub stub(channel);
  grpc::ClientContext ctx;
  grpc::CompletionQueue cq;
  grpc::ByteBuffer req_buf = internal_grpc::std_string_to_byte_buffer(payload.sv);
  grpc::ByteBuffer resp_buf;
  grpc::Status status;

  auto call = stub.PrepareUnaryCall(&ctx, std::string(method.sv), req_buf, &cq);
  call->StartCall();
  call->Finish(&resp_buf, &status, reinterpret_cast<void*>(1));

  void* got_tag = nullptr;
  bool ok = false;
  cq.Next(&got_tag, &ok);

  std::string resp_str = status.ok() ? internal_grpc::byte_buffer_to_std_string(resp_buf) : "";
  return {static_cast<int32_t>(status.error_code()), reg->copy_string(resp_str)};
}

}  // namespace modules::grpc_grpc
