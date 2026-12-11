import Cjr.Cangjie.ByteArtifact

namespace Mailman
open Cjr Cjr.Cangjie.ByteArtifact

def domain := "local.edu"
def listName := "reading-group"
def address := listName ++ "@" ++ domain
def joinAddress := listName ++ "-join@" ++ domain
def leaveAddress := listName ++ "-leave@" ++ domain

inductive Event where
  | requestJoin | confirmJoin | requestLeave | confirmLeave

def next (subscribed : Bool) : Event → Bool
  | .confirmJoin => true
  | .confirmLeave => false
  | _ => subscribed

theorem membership_changes_after_confirmation (wasSubscribed : Bool) :
    next (next wasSubscribed .requestJoin) .confirmJoin = true ∧
    next (next wasSubscribed .requestLeave) .confirmLeave = false ∧
    next wasSubscribed .requestJoin = wasSubscribed ∧
    next wasSubscribed .requestLeave = wasSubscribed :=
  ⟨rfl,rfl,rfl,rfl⟩

theorem expected_addresses :
    address = "reading-group@local.edu" ∧ joinAddress = "reading-group-join@local.edu" ∧
    leaveAddress = "reading-group-leave@local.edu" := by decide

/-- Mailman supplies authorization of confirmations, list membership and
recipient expansion. Postfix supplies LMTP routing and local mbox delivery. -/
def script := (include_str "setup.sh.inc")
  |>.replace "LOCAL_DOMAIN" domain
  |>.replace "READING_ADDRESS" address

def bytes := script.toUTF8.data.toList
theorem emitted_setup (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end Mailman
