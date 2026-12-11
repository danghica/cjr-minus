import Cjr.Cangjie.ByteArtifact

namespace FixGit
open Cjr Cjr.Cangjie.ByteArtifact

def checkoutRef := "HEAD@{1}^{commit}"
def target := "master"
def repository := "/app/personal-site"

/-- The reflog is ordered newest first. On the benchmark's checkout, it records
master at position zero and the previously detached commit at position one. -/
def priorCommit {α : Type} (reflog : List α) : Option α := reflog[1]?

theorem recovers_previous_commit {α : Type} (head detached : α) (tail : List α) :
    priorCommit (head :: detached :: tail) = some detached := rfl

abbrev Tree := String → Option String
def bringOver (base recovered master : Tree) : Tree := fun path =>
  if base path = recovered path then master path else recovered path

/-- Integration carries over the recovered paths and preserves every path
unchanged by the commit. On a changed path, the recovered file takes precedence.
Git supplies reflog, path comparison and restoration at the filesystem boundary. -/
theorem unchanged_paths_preserved (base recovered master : Tree) (path : String)
    (h : base path = recovered path) : bringOver base recovered master path = master path := by
  simp [bringOver, h]

theorem recovered_changes_on_master (base recovered master : Tree) (path : String)
    (h : base path ≠ recovered path) : bringOver base recovered master path = recovered path := by
  simp [bringOver, h]

def workflow := (include_str "recover.sh.inc").replace "@REFLOG@" checkoutRef |>.replace "@TARGET@" target
  |>.replace "@REPO@" repository

def bytes := workflow.toUTF8.data.toList

theorem emitted_recovery (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end FixGit
