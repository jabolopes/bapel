module grpc.grpc_test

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
  region server_reg : Global {
    let kv = sync region creg : server_reg {
      struct KvState { entries = Map.mk creg }
    };

    let server = GrpcServer.mk (server_reg, "127.0.0.1:0");

    KvService_register_Put (&server, fn [kv] (call) {
      let req = call.req;
      if req.key.size () == 0 {
        return (grpc_invalid_argument (), struct PutResponse { ok = false });
      }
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
    expect_true (port > 0, "server bound to ephemeral port", &fails);
    let addr = format_string (server_reg, "127.0.0.1:{port}");

    // Fire 16 concurrent typed Put + Get protobuf RPCs.
    let pool = ThreadPool.global ();
    let err_count = Mutex.mk (server_reg, 0);
    pool.parallel_for (16, fn [addr, err_count] (i) {
      region client_reg : Global {
        let key = format_string (client_reg, "k{i}");
        let val = format_string (client_reg, "v{i}");
        let put_req = struct PutRequest { key = key, value = val };
        let (put_st, put_resp) = KvService_Put (client_reg, addr, &put_req);

        let get_req = struct GetRequest { key = key };
        let (get_st, get_resp) = KvService_Get (client_reg, addr, &get_req);

        if put_st != grpc_ok () || !put_resp.ok || get_st != grpc_ok () || !get_resp.found || !String.eq (get_resp.value, val) {
          err_count.lock (fn (c) { *c <- *c + 1; });
        }
      };
    });

    let n_errs = err_count.lock (fn (c) { *c });
    expect_true (n_errs == 0, "all 16 concurrent Put+Get RPCs succeeded", &fails);

    // Verify InvalidArgument on empty key.
    let empty_req = struct PutRequest {
      key = "".clone_into server_reg,
      value = "x".clone_into server_reg
    };
    let (inv_st, inv_resp) = KvService_Put (server_reg, addr, &empty_req);
    expect_true (inv_st == grpc_invalid_argument (), "empty key returns invalid_argument", &fails);
    expect_true (!inv_resp.ok, "empty key returns ok=false", &fails);

    // Verify NotFound on missing key.
    let miss_req = struct GetRequest { key = "missing_key".clone_into server_reg };
    let (nf_st, nf_resp) = KvService_Get (server_reg, addr, &miss_req);
    expect_true (nf_st == grpc_not_found (), "missing key returns not_found", &fails);
    expect_true (!nf_resp.found, "missing key returns found=false", &fails);
    expect_eq_str (nf_resp.value, "", "missing key returns empty value", &fails);

    server.shutdown ();
  };
  if fails != 0 { 1 } else { 0 }
}
