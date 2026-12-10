import Scheduling.Kernel

namespace Scheduling.UTC

def leap (y : Nat) := y % 400 == 0 || (y % 4 == 0 && y % 100 != 0)
def months (y : Nat) : List Nat :=
  [31, if leap y then 29 else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

def years := (List.range 9999).map fun i => (months (i+1)).sum

/-- Convert an ordinal within a sequence of Gregorian years or months to its
zero-based period index and offset within that period. -/
def locate : List Nat → Nat → Option (Nat × Nat)
  | [], _ => none
  | w :: ws, d => if d < w then some (0,d) else (locate ws (d-w)).map fun (i,r) => (i+1,r)

def ordinal : List Nat → Nat → Nat → Option Nat
  | [], _, _ => none
  | w :: _, 0, r => if r < w then some r else none
  | w :: ws, i+1, r => (ordinal ws i r).map (w + ·)

theorem locate_iff (ws : List Nat) (d i r : Nat) :
    locate ws d = some (i,r) ↔ ordinal ws i r = some d := by
  induction ws generalizing d i with
  | nil => simp [locate, ordinal]
  | cons w ws ih =>
    cases i with
    | zero =>
      simp [locate, ordinal]
      split <;> simp [Option.map_eq_some_iff] <;> omega
    | succ i =>
      simp only [locate, ordinal]
      by_cases h : d < w
      · simp [h]
        omega
      · simp [h, Option.map_eq_some_iff]
        constructor
        · intro hj
          exact ⟨d-w, (ih _ _).mp hj, by omega⟩
        · rintro ⟨k, hk, rfl⟩
          exact (ih _ _).mpr (by simpa using hk)

theorem locate_exists (ws : List Nat) {d : Nat} (h : d < ws.sum) :
    ∃ i r, locate ws d = some (i,r) := by
  induction ws generalizing d with
  | nil => simp at h
  | cons w ws ih =>
    by_cases hw : d < w
    · exact ⟨0,d, by simp [locate,hw]⟩
    · simp only [List.sum_cons] at h
      obtain ⟨i,r,hr⟩ := ih (d := d-w) (by omega)
      exact ⟨i+1,r, by simp [locate,hw,hr]⟩

/-- Exactly n decimal digits, most significant first. -/
def digits : Nat → Nat → List Nat
  | 0, _ => []
  | n+1, x => digits n (x/10) ++ [48+x%10]

def decimal (xs : List Nat) := xs.foldl (fun a b => a*10 + (b-48)) 0

theorem digits_length (w n : Nat) : (digits w n).length = w := by
  induction w generalizing n <;> simp [digits, *]

theorem digits_decimal (w n : Nat) (h : n < 10^w) : decimal (digits w n) = n := by
  induction w generalizing n with
  | zero => simp at h; simp [digits, decimal, h]
  | succ w ih =>
    rw [Nat.pow_succ] at h
    have hg := ih (n/10) ((Nat.div_lt_iff_lt_mul (by decide)).mpr h)
    simp only [digits, decimal, List.foldl_append, List.foldl_cons, List.foldl_nil] at *
    omega

structure Fields where
  year : Nat
  month : Nat
  day : Nat
  hour : Nat
  minute : Nat
  second : Nat
  deriving BEq, DecidableEq, Repr

def Fields.seconds (f : Fields) : Option Nat := do
  guard (f.year > 0 && f.month > 0 && f.day > 0 && f.hour < 24 && f.minute < 60 && f.second < 60)
  let doy ← ordinal (months f.year) (f.month-1) (f.day-1)
  let day ← ordinal years (f.year-1) doy
  return day*86400 + f.hour*3600 + f.minute*60 + f.second

def fields (t : Nat) : Option Fields := do
  let (y,doy) ← locate years (t/86400)
  let (m,d) ← locate (months (y+1)) doy
  return ⟨y+1,m+1,d+1,t/3600%24,t/60%60,t%60⟩

theorem fields_seconds {t : Nat} {f : Fields} (h : fields t = some f) : f.seconds = some t := by
  unfold fields at h
  cases hy : locate years (t/86400) with
  | none => simp [hy] at h
  | some p =>
    obtain ⟨y,doy⟩ := p
    cases hm : locate (months (y+1)) doy with
    | none => simp [hy,hm] at h
    | some p =>
      obtain ⟨m,d⟩ := p
      simp [hy,hm] at h
      subst f
      simp [Fields.seconds, guard, (locate_iff _ _ _ _).mp hy, (locate_iff _ _ _ _).mp hm,
        Nat.mod_lt _ (by decide : 0 < 24), Nat.mod_lt _ (by decide : 0 < 60)]
      omega

def Fields.bytes (f : Fields) : List Nat :=
  digits 4 f.year ++ digits 2 f.month ++ digits 2 f.day ++ [84] ++ digits 2 f.hour ++
  digits 2 f.minute ++ digits 2 f.second ++ [90]

def readFields (xs : List Nat) : Option Fields := do
  let [a,b,c,d,e,f,g,h,84,i,j,k,l,m,n,90] := xs | none
  let parts := [[a,b,c,d],[e,f],[g,h],[i,j],[k,l],[m,n]]
  guard (parts.all fun part => part.all fun x => 48 ≤ x && x ≤ 57)
  return ⟨decimal [a,b,c,d], decimal [e,f], decimal [g,h], decimal [i,j],
    decimal [k,l], decimal [m,n]⟩

def read (xs : List Nat) : Option Nat := (readFields xs).bind Fields.seconds

theorem read_bytes (f : Fields) (hy : f.year < 10000) (hm : f.month < 100) (hd : f.day < 100)
    (hh : f.hour < 100) (hmin : f.minute < 100) (hs : f.second < 100) :
    readFields f.bytes = some f := by
  cases f
  dsimp only at *
  simp [readFields, Fields.bytes, digits, decimal, guard, List.all_cons,
    show ∀ n : Nat, 48 + n % 10 ≤ 57 from fun n => by omega]
  all_goals omega

theorem locate_bound {ws : List Nat} {day i r : Nat} (h : locate ws day = some (i,r)) :
    ∃ w, ws[i]? = some w ∧ r < w := by
  induction ws generalizing day i with
  | nil => simp [locate] at h
  | cons w ws ih =>
    simp only [locate] at h
    split at h
    · cases h
      exact ⟨_,rfl,by assumption⟩
    · cases he : locate ws (day-w) with
      | none => simp [he] at h
      | some p =>
        obtain ⟨j,k⟩ := p
        simp [he] at h
        obtain ⟨rfl,rfl⟩ := h
        exact ih he

def inRange (t : Nat) := t / 86400 < years.sum

theorem fields_exist {t : Nat} (h : inRange t) : ∃ f, fields t = some f := by
  obtain ⟨y,doy,hy⟩ := locate_exists years h
  obtain ⟨w,hw,hd⟩ := locate_bound hy
  obtain ⟨_,eqw⟩ := List.getElem_of_getElem? hw
  simp only [years, List.getElem_map, List.getElem_range] at eqw
  rw [← eqw] at hd
  obtain ⟨m,d,hm⟩ := locate_exists _ hd
  exact ⟨⟨y+1,m+1,d+1,t/3600%24,t/60%60,t%60⟩, by simp [fields,hy,hm]⟩

theorem read_formatted {t : Nat} {f : Fields} (h : fields t = some f) : read f.bytes = some t := by
  have hs := fields_seconds h
  unfold fields at h
  cases hy : locate years (t/86400) with
  | none => simp [hy] at h
  | some p =>
    obtain ⟨y,doy⟩ := p
    cases hm : locate (months (y+1)) doy with
    | none => simp [hy,hm] at h
    | some p =>
      obtain ⟨m,d⟩ := p
      obtain ⟨_,hw,_⟩ := locate_bound hy
      obtain ⟨iy,_⟩ := List.getElem_of_getElem? hw
      simp only [years, List.length_map, List.length_range] at iy
      obtain ⟨w,hw,hd⟩ := locate_bound hm
      obtain ⟨im,_⟩ := List.getElem_of_getElem? hw
      have hwmem := List.mem_of_getElem? hw
      have hwle : w ≤ 31 := by
        simp [months] at hwmem
        split at hwmem <;> omega
      simp only [months, List.length_cons, List.length_nil] at im
      simp [hy,hm] at h
      subst f
      unfold read
      rw [read_bytes] <;> first | exact hs | dsimp only; omega

end Scheduling.UTC
