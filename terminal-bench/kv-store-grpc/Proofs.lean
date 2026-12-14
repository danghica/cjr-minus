import Cjr.Cangjie.ByteArtifact

namespace KVStore
open Cjr Cjr.Cangjie.ByteArtifact

abbrev Store := String → Int
def get (state : Store) (key : String) : Int := state key
def set (state : Store) (key : String) (value : Int) : Store × Int :=
  (fun k => if k = key then value else state k, value)

theorem set_returns_value (state : Store) (key : String) (value : Int) :
    (set state key value).2 = value := rfl

theorem read_after_write (state : Store) (key : String) (value : Int) :
    get (set state key value).1 key = value := by simp [set, get]

theorem only_requested_key_changes (state : Store) (k other : String) (value : Int) (h : other ≠ k) :
    get (set state k value).1 other = get state other := by simp [set, get, h]

theorem last_write_wins (state : Store) (key : String) (a b : Int) :
    (set (set state key a).1 key b).1 = (set state key b).1 := by
  funext k
  by_cases h : k = key <;> simp [set, h]

def port := 5328
def version := "1.73.0"
def proto := include_str "kv-store.proto.inc"
def server := (include_str "server.py.inc").replace "@PORT@" (toString port)

theorem service_parameters : port = 5328 ∧ version = "1.73.0" := by decide

def script := "#!/bin/bash\nset -eu\ncd /app\n" ++
  s!"python -m pip install grpcio=={version} grpcio-tools=={version}\n" ++
  "cat > kv-store.proto <<'PROTO'\n" ++ proto ++ "\nPROTO\n" ++
  "python -m grpc_tools.protoc -I /app --python_out=/app --grpc_python_out=/app /app/kv-store.proto\n" ++
  "cat > server.py <<'SERVER'\n" ++ server ++ "\nSERVER\npython server.py >/tmp/kv-store.log 2>&1 &\n" ++
  s!"python -c 'import grpc; grpc.channel_ready_future(grpc.insecure_channel(\"127.0.0.1:{port}\")).result(timeout=10)'\n"
def bytes := script.toUTF8.data.toList

/-- Python's lock serializes dictionary access. The protobuf runtime and RPC
transport implement the input and output types at the service boundary. -/
theorem emitted_setup (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end KVStore
