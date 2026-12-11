import Cjr.Cangjie.ByteArtifact

namespace CustomMemoryHeapCrash
open Cjr Cjr.Cangjie.ByteArtifact

inductive Allocator where | system | arena deriving DecidableEq
inductive Phase where | init | simulation | cleanup deriving DecidableEq

def allocator : Phase → Allocator
  | .simulation => .arena
  | _ => .system

abbrev matched (acquire release : Phase) : Prop := allocator acquire = allocator release

theorem early_registration_matches_cleanup : matched .init .cleanup := by decide
theorem delayed_registration_mismatches_cleanup : ¬matched .simulation .cleanup := by decide

/-- The patched C++ runtime registers its global facet list on the first
post-initialization call to use_facet. Force this call in user_init, when
main.cpp still routes global allocations to malloc. Its cleanup uses the
same system allocator after main.cpp shuts down the custom arena. -/
def source := "#include \"user.h\"\n\n" ++
  "namespace std { void _Facet_Register_impl(); }\n\n" ++
  "void user_init() { std::_Facet_Register_impl(); }\n" ++
  "void user_cleanup() {}\nvoid user_main() {}\n"

def script := "#!/bin/sh\nset -eu\ncd /app\ncat > user.cpp <<'CJR_CPP'\n" ++ source ++ "CJR_CPP\n"
def bytes := script.toUTF8.data.toList
theorem emitted_repair (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end CustomMemoryHeapCrash
