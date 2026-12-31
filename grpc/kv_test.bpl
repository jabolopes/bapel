module grpc.kv_test

imports {
  bapel.collections
  bapel.core
  bapel.format
  bapel.region
  bapel.sync
  bapel.thread
  grpc.grpc
  grpc.kv_pb
}

scope ['r: Region] {
  type KvState = struct {
    entries: Map 'r (String 'r) (String 'r)
  }
}

fn expect_eq_str(got: String, want: String, label: String, fails: &i32) -> () {
  if !String.eq (got, want) {
    let out = Stderr.mk ();
    format (&out, "FAIL: {label}: got \"{got}\", want \"{want}\"\n");
    *fails <- *fails + 1;
  }
}

fn expect_true(cond: bool, label: String, fails: &i32) -> () {
  if !cond {
    let out = Stderr.mk ();
    format (&out, "FAIL: {label}\n");
    *fails <- *fails + 1;
  }
}

pub fn main() -> i32 {
  let fails: i32 = 0;
  region test_reg : Global {
    let kv = sync region creg : test_reg {
      struct KvState { entries = Map.mk creg }
    };

    let server = GrpcServer.mk (test_reg, "127.0.0.1:0");

    KvService_register_Put (&server, fn [kv] (call) {
      let req = call.req;
      kv.lock (fn [req] (creg, state) {
        state.entries.insert (req.key.clone_into creg, req.value.clone_into creg);
      });
      (grpc_ok (), struct PutResponse { ok = true })
    });

    KvService_register_Get (&server, fn [kv] (call) {
      let rpc_reg = call.reg;
      let req = call.req;
      let found = kv.lock (fn [rpc_reg, req] (creg, state) {
        let k = req.key.clone_into creg;
        match state.entries.get &k {
          some v => Optional.some (v.clone_into rpc_reg),
          none _ => Optional.none ()
        }
      });
      match found {
        some v => (grpc_ok (), struct GetResponse { value = v, found = true }),
        none _ => (grpc_not_found (), struct GetResponse { value = "".clone_into rpc_reg, found = false })
      }
    });

    let port = server.start ();
    expect_true (port > 0, "server started", &fails);
    let addr = format_string (test_reg, "127.0.0.1:{port}");

    let put_req = struct PutRequest {
      key = "hello".clone_into test_reg,
      value = "world".clone_into test_reg
    };
    let (put_code, put_resp) = KvService_Put (test_reg, addr, &put_req);
    expect_true (put_code == grpc_ok (), "Put status OK", &fails);
    expect_true (put_resp.ok, "Put response ok", &fails);

    let get_req = struct GetRequest { key = "hello".clone_into test_reg };
    let (get_code, get_resp) = KvService_Get (test_reg, addr, &get_req);
    expect_true (get_code == grpc_ok (), "Get status OK", &fails);
    expect_true (get_resp.found, "Get response found", &fails);
    expect_eq_str (get_resp.value, "world", "Get response value", &fails);

    let miss_req = struct GetRequest { key = "missing".clone_into test_reg };
    let (miss_code, miss_resp) = KvService_Get (test_reg, addr, &miss_req);
    expect_true (miss_code == grpc_not_found (), "Get missing status NOT_FOUND", &fails);
    expect_true (!miss_resp.found, "Get missing found=false", &fails);

    server.shutdown ();
  };
  fails
}
