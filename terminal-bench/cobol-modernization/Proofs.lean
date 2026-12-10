import Std
namespace BookForum

structure Account where
  id : Nat
  balance : Nat
  deriving DecidableEq
structure Book where
  id : Nat
  owner : Nat
  deriving DecidableEq
structure Sale where
  buyer : Nat
  seller : Nat
  book : Nat
  amount : Nat
  deriving DecidableEq
structure Store where
  accounts : List Account
  books : List Book
  log : List Sale
  deriving DecidableEq

def valid (s : Store) (t : Sale) : Bool :=
  s.accounts.any (fun a => a.id == t.buyer) && s.accounts.any (fun a => a.id == t.seller) &&
  s.books.any (fun b => b.id == t.book && b.owner == t.seller)

def update (t : Sale) (a : Account) : Account :=
  let debit := if a.id = t.buyer then ((a.balance-t.amount)+(t.amount-a.balance)) % 10^10 else a.balance
  {a with balance := if a.id = t.seller then (debit+t.amount) % 10^10 else debit}

def applySale (s : Store) (t : Sale) : Store :=
  if valid s t then
    ⟨s.accounts.map (update t),s.books.map (fun b => if b.id = t.book then {b with owner:=t.buyer} else b),s.log++[t]⟩
  else s

theorem reject_unchanged (h : valid s t = false) : applySale s t = s := by simp [applySale,h]

theorem valid_log (h : valid s t = true) : (applySale s t).log = s.log ++ [t] := by simp [applySale,h]

/-- Successful settlement updates each matching book to the buyer, preserving other records and order. -/
theorem ownership (h : valid s t = true) :
    (applySale s t).books.map Book.owner = s.books.map (fun b => if b.id = t.book then t.buyer else b.owner) := by
  simp only [applySale,h,if_true,List.map_map]
  apply List.map_congr_left
  intro b _; simp; split <;> rfl

/-- A funded debit and a credit that fits the decimal field conserve total money for distinct accounts. -/
theorem balance_conserved (t : Sale) (b s : Account) (hb : b.id = t.buyer) (hs : s.id = t.seller)
    (hne : t.buyer ≠ t.seller) (funded : t.amount ≤ b.balance) (fitsB : b.balance < 10^10)
    (fitsS : s.balance+t.amount < 10^10) :
    (update t b).balance + (update t s).balance = b.balance+s.balance := by
  have hd : t.amount - b.balance = 0 := Nat.sub_eq_zero_of_le funded
  simp [update,hb,hs,hne,Ne.symm hne,hd,Nat.mod_eq_of_lt fitsS,
    Nat.mod_eq_of_lt (show b.balance-t.amount < 10^10 by omega)]
  omega
end BookForum
