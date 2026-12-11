import Cjr.Cangjie.ByteArtifact

namespace SanitizeGitRepo
open Cjr Cjr.Cangjie.ByteArtifact

inductive Secret where | accessId | awsSecret | github | huggingFace
  deriving DecidableEq

def placeholder : Secret → String
  | .accessId => "<your-aws-access-key-id>"
  | .awsSecret => "<your-aws-secret-access-key>"
  | .github => "<your-github-token>"
  | .huggingFace => "<your-huggingface-token>"

def redact (classify : String → Option Secret) (token : String) :=
  match classify token with
  | some secret => placeholder secret
  | none => token

theorem uncontaminated_token (scanner : String → Option Secret) (s : String)
    (h : scanner s = none) : redact scanner s = s := by simp [redact,h]

theorem classified_token_redacted (scanner : String → Option Secret) (s : String) (secret : Secret)
    (h : scanner s = some secret) : redact scanner s = placeholder secret := by simp [redact,h]

theorem stable_placeholders (scanner : String → Option Secret) (s : String)
    (h : ∀ k, scanner (placeholder k) = none) : redact scanner (redact scanner s) = redact scanner s := by
  unfold redact
  cases hscan : scanner s <;> simp [h,hscan]

/-- Git supplies the tracked working-tree paths. Python's regex engine
identifies literal credential spans and leaves all other bytes intact. -/
def script := "#!/bin/sh\nset -eu\ncd /app/dclm\nif ! command -v curl >/dev/null; then apt-get update; apt-get install -y --no-install-recommends curl ca-certificates; fi\npython3 - <<'CJR_SANITIZE'\n" ++
  ((include_str "sanitize.py.inc")
    |>.replace "PLACEHOLDER_ACCESS" (placeholder .accessId)
    |>.replace "PLACEHOLDER_SECRET" (placeholder .awsSecret)
    |>.replace "PLACEHOLDER_GITHUB" (placeholder .github)
    |>.replace "PLACEHOLDER_HF" (placeholder .huggingFace)) ++
  "CJR_SANITIZE\n"

def bytes := script.toUTF8.data.toList
theorem emitted_redaction (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end SanitizeGitRepo
