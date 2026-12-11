import Cjr.Cangjie.ByteArtifact

namespace FinancialDocumentProcessor
open Cjr Cjr.Cangjie.ByteArtifact

def preferredTotal (total due : Option Int) : Option Int :=
  total.or due

theorem explicit_total_wins (a b : Int) : preferredTotal (some a) (some b) = some a := rfl
theorem missing_total_uses_due (b : Int) : preferredTotal none (some b) = some b := rfl

def cents (whole fractional : Int) := 100 * whole + fractional

theorem cents_evaluates (whole fractional : Int) (s : State) :
    Evaluates (.binOp .plus (.binOp .mul (int 100) (int whole)) (int fractional)) s
      (.lit (.int (cents whole fractional))) s :=
  .binop (.binop (.value _ _) (.value _ _) rfl) (.value _ _) rfl

def vat (listed : Option Int) : Int := listed.getD 0
theorem missing_tax_zero : vat none = 0 := rfl

/-- Poppler and Tesseract supply the ordered document text. Decimal
arithmetic supplies exact additions for currency amounts and Python
publishes the classified files and their CSV. -/
def script := "#!/bin/sh\nset -eu\ncd /app\n" ++
  "apt-get update\napt-get install -y --no-install-recommends python3 poppler-utils tesseract-ocr curl ca-certificates\n" ++
  "export OMP_THREAD_LIMIT=1\npython3 - <<'CJR_INVOICE'\n" ++
  (include_str "import.py.inc") ++ "CJR_INVOICE\n"

def bytes := script.toUTF8.data.toList
theorem emitted_processor (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end FinancialDocumentProcessor
