import Cjr.Cangjie.ByteArtifact

namespace HfModelInference
open Cjr Cjr.Cangjie.ByteArtifact

def model := "distilbert/distilbert-base-uncased-finetuned-sst-2-english"
def modelPath := "/app/model_cache/sentiment_model"
def host := "0.0.0.0"
def port := 5000
def classes := ["negative", "positive"]

def status (recognizedText : Bool) := if recognizedText then 200 else 400

theorem status_for_text (valid : Bool) : status valid = 400 ↔ valid = false := by
  cases valid <;> decide

def choose (negative positive : Int) : String :=
  if negative < positive then "positive" else "negative"

theorem selected_has_max_confidence (n p : Int) :
    (choose n p = "positive" ↔ n < p) ∧ (choose n p = "negative" ↔ p ≤ n) := by
  by_cases h : n < p <;> simp [choose,h] <;> omega

theorem exposed_service :
    modelPath = "/app/model_cache/sentiment_model" ∧ host = "0.0.0.0" ∧ port = 5000 := by
  decide

/-- The Hugging Face model provides its two label IDs and logits, Torch
softmax provides their normalized probabilities, and Flask handles HTTP.
The setup fetches only the safetensors weights and tokenizer configuration. -/
def script := "#!/bin/sh\nset -eu\ncd /app\n" ++
  "export HF_HUB_DISABLE_XET=1\npython3 - <<'DOWNLOAD'\nfrom huggingface_hub import snapshot_download\n" ++
  s!"snapshot_download('{model}', local_dir='{modelPath}', allow_patterns=['config.json','model.safetensors','vocab.txt','tokenizer_config.json','special_tokens_map.json','tokenizer.json'])\nDOWNLOAD\n" ++
  "cat > service.py <<'CJR_SERVICE'\n" ++ ((include_str "service.py.inc")
    |>.replace "MODEL_PATH" modelPath |>.replace "LISTEN_HOST" host |>.replace "LISTEN_PORT" (toString port)) ++
  "CJR_SERVICE\npython3 service.py > /app/service.log 2>&1 &\n" ++
  s!"python3 - <<'READY'\nfrom time import sleep\nfrom urllib.request import urlopen\nfor _ in range(120):\n    try:\n        with urlopen('http://127.0.0.1:{port}/', timeout=1):\n            break\n    except OSError:\n        sleep(1)\nelse:\n    raise SystemExit('Service did not initialize')\nREADY\n"

def bytes := script.toUTF8.data.toList
theorem emitted_service (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end HfModelInference
