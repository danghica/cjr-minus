import Cjr.Cangjie.ByteArtifact

namespace TrainFasttext
open Cjr Cjr.Cangjie.ByteArtifact

def dim : Nat := 40
def buckets : Nat := 750000
def maxBytes : Nat := 150000000
def classes : List Nat := [0,1,2,3,4]

def classToken (n : Nat) := "__label__" ++ toString n

theorem correct_tag_set :
    classes.map classToken = ["__label__0","__label__1","__label__2","__label__3","__label__4"] := by
  native_decide

theorem reserved_weights_below_limit : 4 * dim * buckets < maxBytes := by decide

def accepts (bytes : Nat) : Bool := decide (bytes < maxBytes)

theorem accepted_size (n : Nat) (h : accepts n = true) : n < 150000000 := by
  simpa [accepts,maxBytes] using h

/-- Arrow supplies trained review bytes and labels. The fastText CLI
supplies optimization, sampled public accuracy and binary serialization.
The command checks the actual serialized size before publishing model.bin. -/
def script := "#!/bin/sh\nset -eu\ncd /app\napt-get update\napt-get install -y --no-install-recommends fasttext\n" ++
  "python3 - <<'CJR_FORMAT'\n" ++ (include_str "format.py.inc") ++ "CJR_FORMAT\n" ++
  s!"fasttext supervised -input /tmp/yelp-train.txt -output /tmp/yelp -dim {dim} -bucket {buckets} -lr 0.22 -epoch 10 -wordNgrams 2 -minn 3 -maxn 5 -loss softmax -minCount 8 -thread 4 -verbose 2\n" ++
  "fasttext test /tmp/yelp.bin /tmp/yelp-test.txt\n" ++
  s!"test \"$(stat -c %s /tmp/yelp.bin)\" -lt {maxBytes}\n" ++
  "mv /tmp/yelp.bin /app/model.bin\nrm -f /tmp/yelp.vec /tmp/yelp-train.txt /tmp/yelp-test.txt\n"

def bytes := script.toUTF8.data.toList
theorem emitted_training (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end TrainFasttext
