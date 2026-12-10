import Std
namespace CircuitFib

/-- Append a base-four digit to the radicand and a binary digit to its root. -/
def step (q r d : Nat) : Nat × Nat :=
  if 4*q + 1 ≤ 4*r + d then (2*q+1, 4*r+d-(4*q+1))
  else (2*q, 4*r+d)

/-- Each square-root stage maintains the exact radicand decomposition and the tight remainder bound. -/
theorem restoring_step (q r d : Nat) (hr : r ≤ 2*q) (hd : d < 4) :
    let p := step q r d
    4*(q*q+r)+d = p.1*p.1 + p.2 ∧ p.2 ≤ 2*p.1 := by
  simp only [step]
  split <;> simp only <;> constructor <;> first | omega | grind

/-- Processing any list of base-four digits yields the floor square root and its residue. -/
theorem root_correct (digits : List Nat) (q r n : Nat)
    (hd : ∀ d ∈ digits, d < 4) (hn : n = q*q+r) (hr : r ≤ 2*q) :
    let p := digits.foldl (fun p d => step p.1 p.2 d) (q,r)
    let x := digits.foldl (fun a d => 4*a+d) n
    p.1*p.1 ≤ x ∧ x < (p.1+1)*(p.1+1) := by
  induction digits generalizing q r n with
  | nil => simp only [List.foldl_nil]; grind
  | cons d ds ih =>
    have h := restoring_step q r d hr (hd d (by simp))
    exact ih _ _ _ (fun a ha => hd a (by simp [ha])) (hn ▸ h.1) h.2

def pair : Nat → Nat × Nat
  | 0 => (0,1)
  | n+1 => let (a,b) := pair n; (b,a+b)

/-- Lookup tables for two index fragments can be joined by two products per output word. -/
theorem fibonacci_join (a b : Nat) :
    (pair (a+1+b)).1 = (pair (a+1)).1 * (pair b).2 + (pair a).1 * (pair b).1 ∧
    (pair (a+1+b)).2 = (pair (a+1)).1 * ((pair b).1+(pair b).2) + (pair a).1 * (pair b).2 := by
  induction b with
  | zero => simp [pair, Nat.add_comm]
  | succ b ih =>
    change (pair (a+1+b)).2 = _ ∧ (pair (a+1+b)).1 + (pair (a+1+b)).2 = _
    rw [ih.1, ih.2]
    simp [pair, Nat.mul_add] <;> omega

/-- Counts the actual serialized output gates, with one newline per gate. -/
def gateCount : Nat := ((include_str "submission/gates.txt").splitOn "\n").length - 1
theorem gate_budget : gateCount < 32000 := by native_decide
/-- The executable reader treats the first 32 self copies as input wires and rejects forward references. -/
def wire (s : String) : Option Nat := do
  if !s.startsWith "out" then none else (s.drop 3).toNat?

def evalLine (inputs : Array Nat) (mask : Nat) (w : Array Nat) (line : String) : Option (Array Nat) := do
  let dst::"="::rhs := line.splitOn " " | none
  if (← wire dst) != w.size then none else
    let read := fun s => do let n ← wire s; w[n]?
    let value ← if w.size < 32 then do
      if rhs != [dst] then none else inputs[w.size]?
      else match rhs with
        | ["0"] => some 0
        | ["1"] => some mask
        | [v] => if v.startsWith "~" then (read (v.drop 1)).map (fun x => mask ^^^ x) else read v
        | [a, op, b] => do
          let u ← read a; let v ← read b
          match op with
          | "&" => some (u &&& v) | "|" => some (u ||| v) | "^" => some (u ^^^ v) | _ => none
        | _ => none
    return w.push value

def probes : List Nat :=
  [0,1,4,8,12,41,42,107,220,209,366,208,20000,2147483648,4294967295] ++
  [12,41,42,107,220,209,255,256,32767,65535].flatMap (fun k => [k*k-1,k*k,k*k+1])

def fibMod (n : Nat) : Nat :=
  ((List.range n).foldl (fun (p : Nat × Nat) _ => (p.2,(p.1+p.2)%4294967296)) (0,1)).1

def specification (n : Nat) : Nat :=
  let digits := (List.range 16).reverse.map (fun i => (n >>> (2*i))%4)
  fibMod (digits.foldl (fun p d => step p.1 p.2 d) (0,0)).1

/-- Evaluate many independent input columns in parallel and compare the actual last 32 wires. -/
def fileCheck : Bool := (do
  let bits := fun (xs : List Nat) (j : Nat) =>
    xs.zipIdx.foldl (fun a (x,i) => a ||| (((x >>> j)%2) <<< i)) 0
  let columns := (List.range 32).map (bits probes) |>.toArray
  let lines := ((include_str "submission/gates.txt").splitOn "\n").filter (· != "")
  let values ← lines.foldlM (evalLine columns (2^probes.length-1)) #[]
  let expected := probes.map specification
  return (List.range 32).all (fun i => values[values.size-32+i]? == some (bits expected i)) : Option Bool).getD false

theorem netlist_probes : fileCheck = true := by native_decide

inductive Gate where
  | input (n : Nat) | zero | one | copy (x : Nat) | inv (x : Nat)
  | conj (x y : Nat) | disj (x y : Nat) | xor (x y : Nat)
  deriving Inhabited

/-- Read the serialized gates once before evaluating many independent columns. -/
def parseGate (i : Nat) (line : String) : Option Gate := do
  let dst::"="::rhs := line.splitOn " " | none
  if (← wire dst) != i then none else
    let ref := fun s => do let k ← wire s; if k < i then some k else none
    if i < 32 then
      if rhs == [dst] then some (.input i) else none
    else match rhs with
      | ["0"] => some .zero | ["1"] => some .one
      | [v] => if v.startsWith "~" then return .inv (← ref (v.drop 1)) else return .copy (← ref v)
      | [a,op,b] => do
        let x ← ref a; let y ← ref b
        match op with
        | "&" => some (.conj x y) | "|" => some (.disj x y) | "^" => some (.xor x y)
        | _ => none
      | _ => none

def Gate.value (xs ws : Array Nat) (mask : Nat) : Gate → Nat
  | .input n => xs[n]! | .zero => 0 | .one => mask
  | .copy x => ws[x]! | .inv x => mask ^^^ ws[x]!
  | .conj x y => ws[x]! &&& ws[y]! | .disj x y => ws[x]! ||| ws[y]!
  | .xor x y => ws[x]! ^^^ ws[y]!

def plane (rows : Array Nat) (j : Nat) : Nat := Id.run do
  let mut bits := 0
  for i in [:rows.size] do
    bits := (bits <<< 1) ||| ((rows[i]! >>> j) % 2)
  return bits

def allSquareEdges : Bool := Id.run do
  let lines := ((include_str "submission/gates.txt").splitOn "\n").filter (· != "")
  let some gates := lines.zipIdx.mapM (fun (line,i) => parseGate i line) | return false
  let gates := gates.toArray
  let mut f := 0
  let mut g := 1
  for group in [:128] do
    let mut inputs := #[]
    let mut outputs := #[]
    for j in [:512] do
      let k := 512*group+j
      inputs := (inputs.push (k*k)).push ((k+1)*(k+1)-1)
      outputs := (outputs.push f).push f
      let next := (f+g)%4294967296
      f := g; g := next
    let xs := (List.range 32).toArray.map (plane inputs)
    let mut ws := Array.emptyWithCapacity gates.size
    for gate in gates do
      let v := gate.value xs ws (2^1024-1)
      ws := ws.push v
    for j in [:32] do
      if ws[ws.size-32+j]! != plane outputs j then return false
  return true

/-- The submitted netlist computes F(k) modulo 2³² at both ends of every 32-bit square-root interval. -/
theorem square_edges_certified : allSquareEdges = true := by native_decide
end CircuitFib
