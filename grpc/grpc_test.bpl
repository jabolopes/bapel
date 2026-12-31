module grpc.grpc_test

imports {
  bapel.collections
  bapel.core
  bapel.format
  bapel.region
  bapel.sync
  bapel.thread
  grpc.grpc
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

    // Put: payload is "key=value"
    server.register_unary ("/kv.Store/Put", fn [kv] (rpc_reg, req) {
      let sep = req.find ("=", 0);
      if sep < 0 {
        return (grpc_invalid_argument (), "expected key=value");
      }
      let key = req.substr (0, sep);
      let val = req.substr (sep + 1, req.size () - sep - 1);
      kv.lock (fn [key, val] (creg, state) {
        state.entries.insert (key.clone_into creg, val.clone_into creg);
      });
      (grpc_ok (), "ok")
    });

    // Get: payload is "key"
    server.register_unary ("/kv.Store/Get", fn [kv] (rpc_reg, req) {
      let found = kv.lock (fn [rpc_reg, req] (creg, state) {
        let k = req.clone_into creg;
        match state.entries.get &k {
          some v => Optional.some (v.clone_into rpc_reg),
          none _ => Optional.none ()
        }
      });
      match found {
        some v => (grpc_ok (), v),
        none _ => (grpc_not_found (), "".clone_into rpc_reg)
      }
    });

    let port = server.start ();
    expect_true (port > 0, "server bound to ephemeral port", &fails);
    let addr = format_string (server_reg, "127.0.0.1:{port}");

    // Fire 16 concurrent Put + Get RPCs!
    let pool = ThreadPool.global ();
    let err_count = Mutex.mk (server_reg, 0);
    pool.parallel_for (16, fn [addr, err_count] (i) {
      region client_reg : Global {
        let put_payload = format_string (client_reg, "k{i}=v{i}");
        let (put_st, put_resp) = grpc_call_unary (client_reg, addr, "/kv.Store/Put", put_payload);
        let key = format_string (client_reg, "k{i}");
        let want = format_string (client_reg, "v{i}");
        let (get_st, get_resp) = grpc_call_unary (client_reg, addr, "/kv.Store/Get", key);
        if put_st != grpc_ok () || !String.eq (put_resp, "ok") || get_st != grpc_ok () || !String.eq (get_resp, want) {
          err_count.lock (fn (c) { *c <- *c + 1; });
        }
      };
    });

    let n_errs = err_count.lock (fn (c) { *c });
    expect_true (n_errs == 0, "all 16 concurrent Put+Get RPCs succeeded", &fails);

    // Verify NotFound on missing key
    let (nf_st, _) = grpc_call_unary (server_reg, addr, "/kv.Store/Get", "missing_key");
    expect_true (nf_st == grpc_not_found (), "missing key returns not_found", &fails);

    server.shutdown ();
  };
  if fails != 0 { 1 } else { 0 }
}
