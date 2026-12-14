import Scheduling.Run
import Scheduling.UTC

namespace Scheduling
open Cjr

abbrev Bytes := List Nat
def utf8 (s : String) : Bytes := s.toUTF8.data.toList.map UInt8.toNat

/-- A CJR list is unit or an immutable two-field cell. -/
def cells (encode : α → Val) : List α → Val
  | [] => .lit .unit
  | a :: as => .struct [encode a, cells encode as]

def consCode {x xs : Val} (a : Code x) (as : Code xs) : Code (.struct [x,xs]) :=
  ⟨.struct [] [a.expr,as.expr], fun s =>
    Evaluates.struct_cons (a.correct s) (Evaluates.struct_cons (as.correct s) (Evaluates.struct_nil _ s))⟩

abbrev byteCells := cells (fun n : Nat => num n)

private def emitReverse (xs : Bytes) {v : Val} (tail : Code v) :
    Code (xs.foldl (fun rest (n : Nat) => Val.struct [num n,rest]) v) :=
  match xs with
  | [] => tail
  | x :: rest => emitReverse rest (evaluated (consCode (literal (num x)) tail))

def prefixCode (xs : Bytes) {v : Val} (tail : Code v) :
    Code (xs.foldr (fun (n : Nat) rest => Val.struct [num n,rest]) v) := by
  simpa using emitReverse xs.reverse tail

theorem prefix_cells (xs ys : Bytes) :
    xs.foldr (fun (n : Nat) rest => Val.struct [num n,rest]) (byteCells ys) = byteCells (xs ++ ys) := by
  induction xs <;> simp [*,cells]

def prepend (xs : Bytes) {ys : Bytes} (tail : Code (byteCells ys)) : Code (byteCells (xs ++ ys)) :=
  prefix_cells xs ys ▸ prefixCode xs tail

private def decodeRev (decode : Val → Option α) (acc : List α) : Val → Option (List α)
  | .lit .unit => some acc.reverse
  | .struct [a,as] => do decodeRev decode ((← decode a) :: acc) as
  | _ => none

def decodeCells (decode : Val → Option α) := decodeRev decode []

def readNum : Val → Option Nat
  | .lit (.int (.ofNat n)) => some n
  | _ => none

@[simp] theorem decode_cells {A : Type} {enc : A → Val} {dec : Val → Option A}
    (h : ∀ a, dec (enc a) = some a) (xs : List A) :
    decodeCells dec (cells enc xs) = some xs := by
  suffices aux : ∀ acc, decodeRev dec acc (cells enc xs) = some (acc.reverse ++ xs) by
    simpa [decodeCells] using aux []
  induction xs with
  | nil => simp [decodeRev,cells]
  | cons a xs ih => simp [cells,decodeRev,h,ih,List.append_assoc]

/-- Prepend one decimal field using CJR division, remainder and ASCII arithmetic. -/
def digitPrefix (w n : Nat) (value : Code (num n)) {ys : Bytes} (tail : Code (byteCells ys)) :
    Code (byteCells (UTC.digits w n ++ ys)) :=
  match w with
  | 0 => tail
  | w+1 => by
    let q : Code (num (n/10 : Nat)) := op .div value (literal (num 10)) (by rfl)
    let r : Code (num (n%10 : Nat)) := op .rem value (literal (num 10)) (by rfl)
    have next := consCode (plus (literal (num 48)) r) tail
    have c := digitPrefix w (n/10) q (ys := (48+n%10) :: ys) next
    simpa [UTC.digits,List.append_assoc] using c

def utcPrefix (f : UTC.Fields) {ys : Bytes} (tail : Code (byteCells ys)) :
    Code (byteCells (f.bytes ++ ys)) := by
  let k := digitPrefix 2 f.second (literal (num f.second)) (prepend [90] tail)
  let k := digitPrefix 2 f.minute (literal (num f.minute)) k
  let k := digitPrefix 2 f.hour (literal (num f.hour)) k
  let k := digitPrefix 2 f.day (literal (num f.day)) (prepend [84] k)
  let k := digitPrefix 2 f.month (literal (num f.month)) k
  let k := digitPrefix 4 f.year (literal (num f.year)) k
  simpa only [UTC.Fields.bytes,List.append_assoc] using k

end Scheduling
