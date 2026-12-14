import Cjr.Cangjie.ByteArtifact

namespace MtebRetrieve
open Cjr Cjr.Cangjie.ByteArtifact

def rank : Nat := 5
def query : String := "terminal-bench"
def retrievalPrompt := "为这个句子生成表示以用于检索相关文章："
def model : String := "BAAI/bge-small-zh-v1.5"
def revision := "7999e1d3359715c523056ef9478215996d62a620"
abbrev Scored := String × Int

def before (a b : Scored) := decide (b.2 ≤ a.2)
def sort (rows : List Scored) := rows.mergeSort before
def answer (rows : List Scored) := (sort rows)[rank-1]?

theorem decreasing (rows : List Scored) :
    (sort rows).Pairwise (fun a b => b.2 ≤ a.2) := by
  simpa only [before, decide_eq_true_eq] using
    List.sorted_mergeSort (le := before)
      (fun a b c hab hbc => by
        simp only [before, decide_eq_true_eq] at *
        exact Int.le_trans hbc hab)
      (fun a b => by simp [before, Int.le_total]) rows

theorem fifth_exists (rows : List Scored) (h : rank ≤ rows.length) :
    ∃ row, answer rows = some row ∧ row ∈ rows := by
  have hp : (sort rows).Perm rows := List.mergeSort_perm _ _
  cases he : answer rows with
  | none =>
    have hn := List.getElem?_eq_none_iff.mp he
    rw [hp.length_eq] at hn
    unfold rank at h hn
    omega
  | some row =>
    have hr := List.mem_of_getElem? he
    exact ⟨row,rfl,hp.mem_iff.mp hr⟩

/-- The pinned model supplies embeddings. On normalized vectors the dot
product ranks cosine similarity, with input order breaking exact score ties.
NumPy supplies the finite normalized vector operations. -/
def script :=
  "#!/bin/sh\nset -eu\ncd /app\nexport HF_HUB_DISABLE_XET=1\npython - <<'CJR_MTEB'\n" ++
  "from pathlib import Path\nfrom huggingface_hub import snapshot_download\nfrom sentence_transformers import SentenceTransformer\n" ++
  "texts = Path('data.txt').read_text(encoding='utf-8').splitlines()\n" ++
  s!"local = snapshot_download('{model}', revision='{revision}', ignore_patterns=['*.bin'])\n" ++
  "embed = SentenceTransformer(local, device='cpu')\n" ++
  s!"vectors = embed.encode(['{retrievalPrompt}{query}'] + texts, normalize_embeddings=True)\n" ++
  "scores = vectors[1:] @ vectors[0]\norder = sorted(range(len(texts)), key=lambda i: (-float(scores[i]), i))\n" ++
  s!"answer = texts[order[{rank}-1]]\n" ++
  "Path('result.txt').write_text(answer + '\\n', encoding='utf-8')\nCJR_MTEB\n"

def bytes := script.toUTF8.data.toList
theorem emitted_retrieval (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end MtebRetrieve
