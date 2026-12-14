import Cjr.Execution
import Cjr.Cangjie.Emit

namespace CountDatasetTokens
open Cjr

/-- Tokenization is the external Qwen tokenizer applied separately to each
DeepSeek field, with special token injection disabled. -/
structure Row where
  domain : Nat
  reasoning : Nat
  solution : Nat

def domainOrder := ((include_str "domain-order.txt").splitOn "\n").filter (!·.isEmpty)

theorem science_domains : domainOrder.take 3 = ["biology", "chemistry", "physics"] := by native_decide

def contribution (row : Row) : Nat := if row.domain ≤ 2 then row.reasoning + row.solution else 0
def lit (n : Nat) : Expr := .val (.lit (.int n))
def fields (n : Nat) (row : Row) : List Val :=
  [.lit (.int n), .lit (.int row.domain), .lit (.int row.reasoning), .lit (.int row.solution)]

def body (args : Expr) : Expr :=
  .ifE (.binOp .le (.structLoad args 1) (lit 2))
    (.binOp .plus (.structLoad args 0) (.binOp .plus (.structLoad args 2) (.structLoad args 3)))
    (.structLoad args 0)

def countFunction : Cjr.Cangjie.Fn := {
  name := "countScienceRow", arg := some "args", tys := ["CountRow"], ret := "Int64", body := body (.var "args")
}

def program : Cjr.Cangjie.Prog := {
  structs := [⟨"CountRow", [("total", "Int64"), ("domain", "Int64"),
    ("reasoning", "Int64"), ("solution", "Int64")]⟩],
  fns := [countFunction], main := .val (.lit .unit)
}

def step (acc : Expr) (row : Row) : Expr :=
  .app (.val (.recE none (some "args") countFunction.body))
    (.struct [] [acc, lit row.domain, lit row.reasoning, lit row.solution])

theorem emits_science_count {acc : Expr} {n : Nat} (row : Row) (s : State)
    (h : Evaluates acc s (.lit (.int n)) s) :
    Evaluates (step acc row) s (.lit (.int (n + contribution row : Nat))) s := by
  let vs := fields n row
  have hv : Evaluates (.struct [] [acc, lit row.domain,
      lit row.reasoning, lit row.solution]) s (.struct vs) s :=
    .struct_cons h (.struct_cons (.value _ _) (.struct_cons (.value _ _) (.struct_cons (.value _ _)
      (.struct_nil _ _))))
  apply Evaluates.app (.value _ _) hv
  change Evaluates (body (.val (.struct vs))) _ _ _
  obtain ⟨domain,reasoning,solution⟩ := row
  have hn := Evaluates.struct_field vs (i := 0) (by rfl : vs[0]? = some (.lit (.int n))) s
  have hd := Evaluates.struct_field vs (i := 1) (by rfl : vs[1]? = some (.lit (.int domain))) s
  have ha := Evaluates.struct_field vs (i := 2) (by rfl : vs[2]? = some (.lit (.int reasoning))) s
  have hb := Evaluates.struct_field vs (i := 3) (by rfl : vs[3]? = some (.lit (.int solution))) s
  by_cases hdomain : domain ≤ 2
  · have hs : Evaluates (.binOp .plus (.structLoad (.val (.struct vs)) 2)
        (.structLoad (.val (.struct vs)) 3)) s (.lit (.int (reasoning + solution : Nat))) s :=
      .binop ha hb (by simp [binOpEval])
    exact .if_true (.binop hd (.value _ _) (by simp [binOpEval]; omega))
      (.binop hn hs (by simp [binOpEval, contribution, hdomain]))
  · have hzero : n + contribution ⟨domain,reasoning,solution⟩ = n := by simp [contribution, hdomain]
    rw [hzero]
    exact .if_false (.binop hd (.value _ _) (by simp [binOpEval]; omega)) hn

def count (rows : List Row) : Nat := (rows.map contribution).sum

theorem token_count_correct (rows : List Row) {acc : Expr} {n : Nat} (s : State)
    (h : Evaluates acc s (.lit (.int n)) s) :
    Evaluates (rows.foldl step acc) s (.lit (.int (n + count rows : Nat))) s := by
  induction rows generalizing n acc with
  | nil => simpa [count] using h
  | cons r rs ih =>
    have tail := ih (emits_science_count r s h)
    simpa [count, Nat.add_assoc] using tail

end CountDatasetTokens
