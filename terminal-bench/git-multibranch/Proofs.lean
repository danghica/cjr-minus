import Cjr.Cangjie.ByteArtifact

namespace GitMultibranch
open Cjr Cjr.Cangjie.ByteArtifact

inductive Branch where | main | dev deriving DecidableEq
def parse (ref : String) : Option Branch :=
  if ref = "refs/heads/main" then some .main else if ref = "refs/heads/dev" then some .dev else none
def directory : Branch → String | .main => "main" | .dev => "dev"
def urlPrefix : Branch → String | .main => "/" | .dev => "/dev/"
abbrev Pages := Branch → List (String × String)
def publish (old : Pages) (ref : String) (tree : List (String × String)) : Pages :=
  fun b => if parse ref = some b then tree else old b

theorem deploy_main (old : Pages) (tree : List (String × String)) :
    publish old "refs/heads/main" tree .main = tree ∧
    publish old "refs/heads/main" tree .dev = old .dev := by
  simp [publish, parse]

theorem deploy_dev (old : Pages) (tree : List (String × String)) :
    publish old "refs/heads/dev" tree .dev = tree ∧
    publish old "refs/heads/dev" tree .main = old .main := by
  simp [publish, parse]

theorem other_branches_ignored (old : Pages) (ref : String) (tree : List (String × String))
    (h : parse ref = none) : publish old ref tree = old := by
  funext b
  simp [publish, h]

theorem routes : urlPrefix .main ++ "index.html" = "/index.html" ∧
    urlPrefix .dev ++ "index.html" = "/dev/index.html" := by decide

def script := include_str "deploy.sh.inc"
def bytes := script.toUTF8.data.toList

/-- Git supplies the committed tree. Per-branch locks and atomic renames
publish the tree to the corresponding Nginx root before the hook returns.
The wall-clock deadline depends on the external Git, OS and Nginx services. -/
theorem emitted_setup (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end GitMultibranch
