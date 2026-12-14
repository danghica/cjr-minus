import Cjr.Execution
import Cjr.Cangjie.Emit

namespace DbWalRecovery
open Cjr

def xorKey : Nat := 66
def lit (n : Nat) : Expr := .val (.lit (.int n))
def recover (x : Expr) : Expr := .binOp .bitXor x (lit xorKey)
def decode (x : Nat) : Nat := x ^^^ xorKey

def recoverByte : Cjr.Cangjie.Fn := {
  name := "recoverByte", arg := some "byte", tys := ["Int64"], ret := "Int64",
  body := recover (.var "byte")
}

def program : Cjr.Cangjie.Prog := {
  fns := [recoverByte], main := .val (.lit .unit)
}

theorem evaluates_recover_byte (x : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "byte") recoverByte.body)) (lit x)) s
      (.lit (.int (decode x))) s := by
  apply Evaluates.app (.value _ _) (.value _ _)
  exact .binop (.value _ _) (.value _ _) rfl

private def nibble (c : Char) : Nat :=
  if c.isDigit then c.toNat - '0'.toNat else c.toNat - 'a'.toNat + 10

private def fromHex (acc : List Nat) : List Char → List Nat
  | a :: b :: tail => fromHex (decode (16 * nibble a + nibble b) :: acc) tail
  | _ => acc.reverse

def fixture : List Nat := fromHex [] (include_str "fixture.hex").toList

def be (bytes : List Nat) : Nat := bytes.foldl (fun carry b => carry * 256 + b) 0
def word (bytes : List Nat) := be bytes.reverse
def modulus := 2 ^ 32

def words : List Nat → List Nat
  | a::b::c::d::tail => word [a,b,c,d] :: words tail
  | _ => []

def checksum (sum : Nat × Nat) : List Nat → Nat × Nat
  | a::b::tail =>
    let x := (sum.1 + a + sum.2) % modulus
    let y := (sum.2 + b + x) % modulus
    checksum (x,y) tail
  | _ => sum

def frame (index : Nat) := (fixture.drop (32 + index * (4096 + 24))).take (4096 + 24)
def headerSum := checksum (0,0) (words (fixture.take 24))
def stored (data : List Nat) (offset : Nat) :=
  (be ((data.drop offset).take 4), be ((data.drop (offset+4)).take 4))

def verifyFrame (sum : Nat × Nat) (data : List Nat) :=
  let next := checksum sum (words (data.take 8 ++ data.drop 24))
  (next, next == stored data 16 && (data.drop 8).take 8 == (fixture.drop 16).take 8)

def checkFrames : Nat × Nat × Bool :=
  (List.range 4).foldl (fun (a,b,valid) i =>
    let (sum, ok) := verifyFrame (a,b) (frame i)
    (sum.1,sum.2, valid && ok)) (headerSum.1, headerSum.2, true)

theorem original_wal_valid :
    fixture.length = 32 + 4 * (4096 + 24) ∧
    be (fixture.take 4) = 0x377f0682 ∧
    be ((fixture.drop 8).take 4) = 4096 ∧
    stored fixture 24 = headerSum ∧ checkFrames.2.2 = true := by
  native_decide

end DbWalRecovery
