import Lean
namespace Batching
open Lean

structure Request where
  request_id : String
  prompt_len : Nat
  gen_len : Nat
  deriving FromJson, Inhabited
structure Shape where
  seq_align : Nat
  heads_align : Nat
  hidden_align : Nat
  deriving FromJson, BEq, Inhabited
structure Row where
  request_id : String
  batch_id : String
  shape : Shape
  deriving FromJson, Inhabited

def align (n : Nat) := ((n+63)/64)*64
theorem alignment (n : Nat) : n ≤ align n ∧ align n < n+64 ∧ align n % 64 = 0 := by
  simp [align]; omega

def readLines [FromJson α] (text : String) : Option (List α) := do
  let lines := (text.splitOn "\n").filter (· != "")
  lines.mapM fun l => do let j ← (Json.parse l).toOption; (fromJson? j).toOption

structure Limits where
  cost : Nat
  padThousandths : Nat
  p95ms : Nat
  seqms : Nat

/-- Check a whole bucket from JSON. Latencies are integers in units of 1/10000 ms. -/
def check (requests : List Request) (rows : List Row) (limit : Limits) : Bool := Id.run do
  let mut index : Std.HashMap String Request := {}
  for r in requests do
    if index.contains r.request_id then return false
    index := index.insert r.request_id r
  let mut groups : Std.HashMap String (Array Request) := {}
  let mut shapes : Std.HashMap String Shape := {}
  for row in rows do
    let some r := index.get? row.request_id | return false
    index := index.erase row.request_id
    let sh := row.shape
    if sh.heads_align != 32 || sh.hidden_align != 4096 || sh.seq_align % 64 != 0 ||
        sh.seq_align < align r.prompt_len then return false
    if let some s := shapes.get? row.batch_id then
      if s != sh then return false
    shapes := shapes.insert row.batch_id sh
    groups := groups.insert row.batch_id ((groups.getD row.batch_id #[]).push r)
  if !index.isEmpty || rows.isEmpty then return false
  let mut used : List Nat := []
  let mut cost := 0
  let mut padded := 0
  let mut realTokens := 0
  let mut latencies : List Nat := []
  let mut serial := 0
  for key in groups.keys.mergeSort do
    let batch := groups.getD key #[]
    let shape := (shapes.getD key default).seq_align
    let cold := !used.contains shape
    if cold then
      used := shape::used
      cost := cost + 500*shape^2 + 2*shape*4096
    let g := batch.foldl (fun a r => max a r.gen_len) 0
    let s := batch.foldl (fun a r => max a (align r.prompt_len)) 0
    let squares := g*s^2 + s*g*(g-1) + g*(g-1)*(2*g-1)/6
    let linear := g*s + g*(g-1)/2
    cost := cost + 10000000
    let mut peak := 0
    for i in [:batch.size] do
      let r := batch[i]!
      let a := align r.prompt_len
      cost := cost + 2*a^2 + a*4096 + squares + 2048*linear
      let latency := 20*a^2 + 15*a*4096 + 12*squares + 6*4096*linear + 80000 +
        (if cold && i == 0 then 15000000 else 0)
      peak := max peak latency
      latencies := latency::latencies
      padded := padded + (a-r.prompt_len) + (g-r.gen_len)
      realTokens := realTokens + r.prompt_len + r.gen_len
    serial := serial + peak
  let k := (95*latencies.length+99)/100-1
  let p95 := latencies.mergeSort[k]?.getD 0
  return cost ≤ limit.cost && 1000*padded ≤ limit.padThousandths*realTokens &&
    p95 ≤ limit.p95ms*10000 && serial ≤ limit.seqms*10000

def inputs1 : Option (List Request) := readLines (include_str "environment/task_file/input_data/requests_bucket_1.jsonl")
def inputs2 : Option (List Request) := readLines (include_str "environment/task_file/input_data/requests_bucket_2.jsonl")
def plan1 : Option (List Row) := readLines (include_str "submission/plan_b1.jsonl")
def plan2 : Option (List Row) := readLines (include_str "submission/plan_b2.jsonl")

def certificate : Bool := (do
  let a ← inputs1; let b ← inputs2; let p ← plan1; let q ← plan2
  let count := ((p++q).map (fun r => r.shape.seq_align)).eraseDups.length
  return count ≤ 8 && check a p ⟨300000000000,55,2100000,270000000⟩ &&
    check b q ⟨48000000000,150,210000,32000000⟩ : Option Bool).getD false

/-- The two serialized plans meet coverage, shape, padding, cost and latency limits together. -/
theorem both_plans_certified : certificate = true := by native_decide
end Batching
