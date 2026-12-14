import Scheduling.RuntimeFold
import Scheduling.UTC

namespace Scheduling.UTC
open Cjr

private def natValue (n : Nat) : Val := num n

def natList (ws : List Nat) : Val := streamValue natValue ws

private def valuePair : Option (Nat × Nat) → Val
  | none => .struct [num 0, num 0, num 0]
  | some (i, d) => .struct [num 1, num i, num d]

private def minusCode {a b : Nat} (x : Code (num a)) (y : Code (num b)) (h : b ≤ a) :
    Code (num (a - b : Nat)) :=
  op .minus x y (by simp [binOpEval, Int.ofNat_sub h])

private def locateBody (args : Expr) : Expr :=
  let widths := Expr.structLoad args 0
  let day := Expr.structLoad args 1
  let prior := Expr.structLoad args 2
  let w := Expr.structLoad widths 1
  .ifE (streamEmpty widths) (.val (valuePair none))
    (.ifE (.binOp .le w day)
      (.app (.var "locatePeriod") (.struct []
        [.structLoad widths 2, .binOp .minus day w, .binOp .plus prior (.val (num 1))]))
      (.struct [] [.val (num 1), prior, day]))

private def locateFn : Val := .recE (some "locatePeriod") (some "locateArgs") (locateBody (.var "locateArgs"))

private def locateFromCall (widths day prior : Expr) : Expr :=
  .app (.val locateFn) (.struct [] [widths, day, prior])

private theorem locateFrom_evaluates (ws : List Nat) (d i : Nat) (widths : Code (natList ws))
    (day : Code (num d)) (prior : Code (num i)) (s : State) :
    Evaluates (locateFromCall widths.expr day.expr prior.expr) s
      (valuePair ((locate ws d).map fun (j, r) => (i+j, r))) s := by
  induction ws generalizing d i with
  | nil =>
    apply Evaluates.app (.value _ _)
      (.struct_cons (widths.correct s) (.struct_cons (day.correct s)
        (.struct_cons (prior.correct s) (.struct_nil _ _))))
    let args := literal (.struct [natList [], num d, num i])
    let list := projectCode args 0 (v := natList []) rfl
    exact .if_true (streamEmpty_evaluates natValue [] list s) (.value _ _)
  | cons w ws ih =>
    apply Evaluates.app (.value _ _)
      (.struct_cons (widths.correct s) (.struct_cons (day.correct s)
        (.struct_cons (prior.correct s) (.struct_nil _ _))))
    let args := literal (.struct [natList (w :: ws), num d, num i])
    let list := projectCode args 0 (v := natList (w :: ws)) rfl
    let offset := projectCode args 1 (v := num d) rfl
    let index := projectCode args 2 (v := num i) rfl
    let width := projectCode list 1 (v := num w) rfl
    let tail := projectCode list 2 (v := natList ws) rfl
    apply Evaluates.if_false (streamEmpty_evaluates natValue (w :: ws) list s)
    have test := (leq width offset).correct s
    by_cases h : w ≤ d
    · have ht : decide ((w : Int) ≤ d) = true := by simp [h]
      apply Evaluates.if_true (by simpa only [ht] using test)
      have eqn : (locate (w :: ws) d).map (fun (j, r) => (i+j, r)) =
          (locate ws (d-w)).map fun (j, r) => (i+1+j, r) := by
        have hn : ¬d < w := by omega
        cases he : locate ws (d-w) with
        | none => simp [locate, hn, he]
        | some p =>
          obtain ⟨j, r⟩ := p
          simp [locate, hn, he, Nat.add_assoc, Nat.add_comm 1 j]
      rw [eqn]
      exact ih (d-w) (i+1) tail (minusCode offset width h) (plus index (literal (num 1)))
    · have ht : decide ((w : Int) ≤ d) = false := by simp [h]
      apply Evaluates.if_false (by simpa only [ht] using test)
      have hd : d < w := by omega
      rw [show (locate (w :: ws) d).map (fun (j, r) => (i+j, r)) = some (i,d) by simp [locate, hd]]
      exact .struct_cons (.value _ _)
        (.struct_cons (index.correct s) (.struct_cons (offset.correct s) (.struct_nil _ _)))

def locateCall (widths day : Expr) : Expr := locateFromCall widths day (.val (num 0))

theorem locate_evaluates (ws : List Nat) (d : Nat) (widths : Code (natList ws))
    (day : Code (num d)) (s : State) :
    Evaluates (locateCall widths.expr day.expr) s (valuePair (locate ws d)) s := by
  cases he : locate ws d <;>
    simpa [he] using locateFrom_evaluates ws d 0 widths day (literal (num 0)) s

private def ordinalBody (args : Expr) : Expr :=
  let widths := Expr.structLoad args 0
  let i := Expr.structLoad args 1
  let d := Expr.structLoad args 2
  let prior := Expr.structLoad args 3
  let w := Expr.structLoad widths 1
  .ifE (streamEmpty widths) (.val (tag none))
    (.ifE (.binOp .eq i (.val (num 0)))
      (.ifE (.binOp .le w d) (.val (tag none)) (.binOp .plus prior d))
      (.app (.var "ordinalPeriod") (.struct []
        [.structLoad widths 2, .binOp .minus i (.val (num 1)), d, .binOp .plus prior w])))

private def ordinalFn : Val :=
  .recE (some "ordinalPeriod") (some "ordinalArgs") (ordinalBody (.var "ordinalArgs"))

private def ordinalFromCall (widths i d prior : Expr) : Expr :=
  .app (.val ordinalFn) (.struct [] [widths, i, d, prior])

private theorem ordinalFrom_evaluates (ws : List Nat) (i d p : Nat) (widths : Code (natList ws))
    (index : Code (num i)) (offset : Code (num d)) (prior : Code (num p)) (s : State) :
    Evaluates (ordinalFromCall widths.expr index.expr offset.expr prior.expr) s
      (tag ((ordinal ws i d).map (p + ·))) s := by
  induction ws generalizing i d p with
  | nil =>
    apply Evaluates.app (.value _ _)
      (.struct_cons (widths.correct s) (.struct_cons (index.correct s) (.struct_cons (offset.correct s)
        (.struct_cons (prior.correct s) (.struct_nil _ _)))))
    let args := literal (.struct [natList [], num i, num d, num p])
    let list := projectCode args 0 (v := natList []) rfl
    exact .if_true (streamEmpty_evaluates natValue [] list s) (.value _ _)
  | cons w ws ih =>
    apply Evaluates.app (.value _ _)
      (.struct_cons (widths.correct s) (.struct_cons (index.correct s) (.struct_cons (offset.correct s)
        (.struct_cons (prior.correct s) (.struct_nil _ _)))))
    let args := literal (.struct [natList (w :: ws), num i, num d, num p])
    let list := projectCode args 0 (v := natList (w :: ws)) rfl
    let j := projectCode args 1 (v := num i) rfl
    let r := projectCode args 2 (v := num d) rfl
    let acc := projectCode args 3 (v := num p) rfl
    let width := projectCode list 1 (v := num w) rfl
    let tail := projectCode list 2 (v := natList ws) rfl
    apply Evaluates.if_false (streamEmpty_evaluates natValue (w :: ws) list s)
    cases i with
    | zero =>
      apply Evaluates.if_true (.binop (j.correct s) (.value _ _) rfl)
      have test := (leq width r).correct s
      by_cases h : d < w
      · rw [ordinal, if_pos h]
        exact .if_false ((show decide ((w : Int) ≤ d) = false by simp; omega) ▸ test) ((plus acc r).correct s)
      · rw [ordinal, if_neg h]
        exact .if_true ((show decide ((w : Int) ≤ d) = true by simp; omega) ▸ test) (.value _ _)
    | succ i =>
      have h : binOpEval .eq (num (i+1 : Nat)) (num 0) = some (flag false) := by
        have hn : (i : Int) + 1 ≠ 0 := by omega
        simp [binOpEval, hn]
      apply Evaluates.if_false (.binop (j.correct s) (.value _ _) h)
      let sub : Code (num i) :=
        op .minus j (literal (num 1)) (by simp [binOpEval])
      rw [show (ordinal (w :: ws) (i+1) d).map (p + ·) =
          (ordinal ws i d).map ((p+w) + ·) by simp [ordinal, Option.map_map, Function.comp_def, Nat.add_assoc]]
      exact ih i d (p+w) tail sub r (plus acc width)

def ordinalCall (widths i d : Expr) : Expr := ordinalFromCall widths i d (.val (num 0))

theorem ordinal_evaluates (ws : List Nat) (i d : Nat) (widths : Code (natList ws))
    (index : Code (num i)) (offset : Code (num d)) (s : State) :
    Evaluates (ordinalCall widths.expr index.expr offset.expr) s (tag (ordinal ws i d)) s := by
  cases he : ordinal ws i d <;>
    simpa [he] using ordinalFrom_evaluates ws i d 0 widths index offset (literal (num 0)) s

private def remainder {n : Nat} (x : Code (num n)) (d : Nat) (hd : 0 < d) :
    Code (num (n % d : Nat)) :=
  op .rem x (literal (num d)) (by
    simp [binOpEval, Nat.ne_of_gt hd, Int.tmod_eq_emod_of_nonneg (Int.natCast_nonneg _)])

private def quotient {n : Nat} (x : Code (num n)) (d : Nat) (hd : 0 < d) :
    Code (num (n / d : Nat)) :=
  op .div x (literal (num d)) (by simp [binOpEval, Nat.ne_of_gt hd])

private def isZero {n : Nat} (x : Code (num n)) : Code (flag (n == 0)) :=
  op .eq x (literal (num 0)) (by
    by_cases h : n = 0
    · subst n; rfl
    · have hi : (n : Int) ≠ 0 := by omega
      simp [binOpEval, beq_false_of_ne h, beq_false_of_ne hi])

private def notCode {p : Bool} (c : Code (flag p)) : Code (flag (!p)) :=
  ⟨.ifE c.expr (.val (flag false)) (.val (flag true)), fun s => by
    cases p
    · exact .if_false (c.correct s) (.value _ _)
    · exact .if_true (c.correct s) (.value _ _)⟩

private def andCode {p q : Bool} (a : Code (flag p)) (b : Code (flag q)) : Code (flag (p && q)) :=
  op .and a b rfl

private def leapBody (y : Expr) : Expr :=
  let divides := fun k : Nat => Expr.binOp .eq (.binOp .rem y (.val (num k))) (.val (num 0))
  .ifE (divides 400) (.val (flag true))
    (.binOp .and (divides 4) (.ifE (divides 100) (.val (flag false)) (.val (flag true))))

private theorem leap_evaluates (y : Nat) (year : Code (num y)) (s : State) :
    Evaluates (leapBody year.expr) s (flag (leap y)) s := by
  let a := isZero (remainder year 400 (by decide))
  let b := isZero (remainder year 4 (by decide))
  let c := notCode (isZero (remainder year 100 (by decide)))
  cases h : y % 400 == 0 with
  | true =>
    simpa only [leap, h, Bool.true_or] using
      (Evaluates.if_true (h ▸ a.correct s) (.value (flag true) s) :
        Evaluates (leapBody year.expr) s (flag true) s)
  | false =>
    simpa only [leap, h, Bool.false_or] using
      (Evaluates.if_false (h ▸ a.correct s) ((andCode b c).correct s) :
        Evaluates (leapBody year.expr) s (flag ((y % 4 == 0) && (y % 100 != 0))) s)

private def monthsCall (year : Expr) : Expr :=
  .ifE (leapBody year)
    (.val (natList [31,29,31,30,31,30,31,31,30,31,30,31]))
    (.val (natList [31,28,31,30,31,30,31,31,30,31,30,31]))

private theorem months_evaluates (y : Nat) (year : Code (num y)) (s : State) :
    Evaluates (monthsCall year.expr) s (natList (months y)) s := by
  have test := leap_evaluates y year s
  cases h : leap y
  · rw [months]; simp only [h, Bool.false_eq_true, ↓reduceIte]
    exact .if_false (h ▸ test) (.value _ _)
  · rw [months]; simp only [h, ↓reduceIte]
    exact .if_true (h ▸ test) (.value _ _)

def fieldsValue : Option Fields → Val
  | none => .struct [num 0, num 0, num 0, num 0, num 0, num 0, num 0]
  | some f => .struct [num 1, num f.year, num f.month, num f.day, num f.hour, num f.minute, num f.second]

private def makeFields (year month day time : Expr) : Expr :=
  let inc := fun e => Expr.binOp .plus e (.val (num 1))
  let part := fun (d m : Nat) => Expr.binOp .rem (.binOp .div time (.val (num d))) (.val (num m))
  .struct [] [.val (num 1), year, inc month, inc day, part 3600 24, part 60 60, .binOp .rem time (.val (num 60))]

private theorem makeFields_evaluates (y m d t : Nat) (year : Code (num y)) (month : Code (num m))
    (day : Code (num d)) (time : Code (num t)) (s : State) :
    Evaluates (makeFields year.expr month.expr day.expr time.expr) s
      (fieldsValue (some ⟨y,m+1,d+1,t/3600%24,t/60%60,t%60⟩)) s := by
  let h := remainder (quotient time 3600 (by decide)) 24 (by decide)
  let min := remainder (quotient time 60 (by decide)) 60 (by decide)
  let sec := remainder time 60 (by decide)
  exact .struct_cons (.value _ _) (.struct_cons (year.correct s)
    (.struct_cons ((plus month (literal (num 1))).correct s)
      (.struct_cons ((plus day (literal (num 1))).correct s)
        (.struct_cons (h.correct s) (.struct_cons (min.correct s)
          (.struct_cons (sec.correct s) (.struct_nil _ _)))))))

private def fieldsInMonthFn : Val :=
  let args := Expr.var "fieldsInMonth"
  let month := Expr.structLoad args 0
  .recE none (some "fieldsInMonth")
    (.ifE (.binOp .eq (.structLoad month 0) (.val (num 0))) (.val (fieldsValue none))
      (makeFields (.structLoad args 1) (.structLoad month 1) (.structLoad month 2) (.structLoad args 2)))

private theorem fieldsInMonth_evaluates (ym : Option (Nat × Nat)) (y t : Nat)
    (location : Code (valuePair ym)) (year : Code (num y)) (time : Code (num t)) (s : State) :
    Evaluates (.app (.val fieldsInMonthFn) (.struct [] [location.expr, year.expr, time.expr])) s
      (fieldsValue (ym.map fun (m,d) => ⟨y,m+1,d+1,t/3600%24,t/60%60,t%60⟩)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (location.correct s) (.struct_cons (year.correct s)
      (.struct_cons (time.correct s) (.struct_nil _ _))))
  let args := literal (.struct [valuePair ym, num y, num t])
  let pos := projectCode args 0 (v := valuePair ym) rfl
  let yr := projectCode args 1 (v := num y) rfl
  let clock := projectCode args 2 (v := num t) rfl
  cases ym with
  | none =>
    exact .if_true ((isZero (projectCode pos 0 (v := num 0) rfl)).correct s) (.value _ _)
  | some md =>
    obtain ⟨m,d⟩ := md
    let mark := projectCode pos 0 (v := num 1) rfl
    exact .if_false ((isZero mark).correct s)
      (makeFields_evaluates y m d t yr (projectCode pos 1 rfl) (projectCode pos 2 rfl) clock s)

private def fieldsInYearFn : Val :=
  let args := Expr.var "fieldsInYear"
  let year := Expr.structLoad args 0
  let y := Expr.binOp .plus (.structLoad year 1) (.val (num 1))
  .recE none (some "fieldsInYear")
    (.ifE (.binOp .eq (.structLoad year 0) (.val (num 0))) (.val (fieldsValue none))
      (.app (.val fieldsInMonthFn) (.struct []
        [locateCall (monthsCall y) (.structLoad year 2), y, .structLoad args 1])))

private theorem fieldsInYear_evaluates (yd : Option (Nat × Nat)) (t : Nat)
    (location : Code (valuePair yd)) (time : Code (num t)) (s : State) :
    Evaluates (.app (.val fieldsInYearFn) (.struct [] [location.expr, time.expr])) s
      (fieldsValue (yd.bind fun (y, dy) =>
        (locate (months (y+1)) dy).map fun (m,d) => ⟨y+1,m+1,d+1,t/3600%24,t/60%60,t%60⟩)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (location.correct s) (.struct_cons (time.correct s) (.struct_nil _ _)))
  let args := literal (.struct [valuePair yd, num t])
  let pos := projectCode args 0 (v := valuePair yd) rfl
  let clock := projectCode args 1 (v := num t) rfl
  cases yd with
  | none =>
    let mark := projectCode pos 0 (v := num 0) rfl
    exact .if_true ((isZero mark).correct s) (.value _ _)
  | some yd =>
    obtain ⟨y,dy⟩ := yd
    let mark := projectCode pos 0 (v := num 1) rfl
    apply Evaluates.if_false ((isZero mark).correct s)
    let index := projectCode pos 1 (v := num y) rfl
    let year := plus index (literal (num 1))
    let d := projectCode pos 2 (v := num dy) rfl
    let widths : Code (natList (months (y+1))) := ⟨monthsCall year.expr, months_evaluates (y+1) year⟩
    let month : Code (valuePair (locate (months (y+1)) dy)) :=
      ⟨locateCall widths.expr d.expr, locate_evaluates _ dy widths d⟩
    exact fieldsInMonth_evaluates _ (y+1) t month year clock s

private def fieldsFn : Val :=
  let args := Expr.var "utcArgs"
  let t := Expr.structLoad args 0
  .recE none (some "utcArgs")
    (.app (.val fieldsInYearFn) (.struct []
      [locateCall (.structLoad args 1) (.binOp .div t (.val (num 86400))), t]))

def fieldsWithYearsCall (seconds widths : Expr) : Expr := .app (.val fieldsFn) (.struct [] [seconds, widths])

/-- Calendar arithmetic is evaluated from runtime seconds, with the same
four-digit Gregorian limits as the reference writer. -/
theorem fieldsWithYears_evaluates (t : Nat) (time : Code (num t)) (table : Code (natList years)) (s : State) :
    Evaluates (fieldsWithYearsCall time.expr table.expr) s (fieldsValue (fields t)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (time.correct s) (.struct_cons (table.correct s) (.struct_nil _ _)))
  let args := literal (.struct [num t, natList years])
  let clock := projectCode args 0 (v := num t) rfl
  let day := quotient clock 86400 (by decide)
  let widths := projectCode args 1 (v := natList years) rfl
  let year : Code (valuePair (locate years (t/86400))) :=
    ⟨locateCall widths.expr day.expr, locate_evaluates years (t/86400) widths day⟩
  have h := fieldsInYear_evaluates _ t year clock s
  have eqn : ((locate years (t/86400)).bind fun (y,dy) =>
      (locate (months (y+1)) dy).map fun (m,d) => ⟨y+1,m+1,d+1,t/3600%24,t/60%60,t%60⟩) =
      fields t := by
    unfold fields
    cases locate years (t/86400) with
    | none => rfl
    | some yd =>
      obtain ⟨y,dy⟩ := yd
      cases hm : locate (months (y+1)) dy <;> simp [hm]
  exact eqn ▸ h

def fieldsCall (seconds : Expr) : Expr := fieldsWithYearsCall seconds (.val (natList years))

theorem fields_evaluates (t : Nat) (time : Code (num t)) (s : State) :
    Evaluates (fieldsCall time.expr) s (fieldsValue (fields t)) s :=
  fieldsWithYears_evaluates t time (literal (natList years)) s

private def lessThan (x y : Expr) : Expr :=
  .ifE (.binOp .le y x) (.val (flag false)) (.val (flag true))

private def lessCode {a b : Nat} (x : Code (num a)) (y : Code (num b)) : Code (flag (decide (a < b))) :=
  ⟨lessThan x.expr y.expr, fun s => by
    have test := (leq y x).correct s
    by_cases h : a < b
    · have hn : ¬(b : Int) ≤ a := by omega
      have he : decide ((b : Int) ≤ a) = false := by simp [hn]
      have yes : decide (a < b) = true := by simp [h]
      rw [yes]
      exact .if_false (he ▸ test) (.value _ _)
    · have hn : (b : Int) ≤ a := by omega
      have he : decide ((b : Int) ≤ a) = true := by simp [hn]
      have no : decide (a < b) = false := by simp [h]
      rw [no]
      exact .if_true (he ▸ test) (.value _ _)⟩

private def validDateParts (f : Fields) : Bool :=
  f.year > 0 && f.month > 0 && f.day > 0 && f.hour < 24 && f.minute < 60 && f.second < 60

private def validDateBody (args : Expr) : Expr :=
  let p := fun i n : Nat => lessThan (.val (num n)) (.structLoad args i)
  let below := fun i n : Nat => lessThan (.structLoad args i) (.val (num n))
  .binOp .and (.binOp .and (.binOp .and (.binOp .and (.binOp .and
    (p 1 0) (p 2 0)) (p 3 0)) (below 4 24)) (below 5 60)) (below 6 60)

private theorem validDate_evaluates (f : Fields) (v : Code (fieldsValue (some f))) (s : State) :
    Evaluates (validDateBody v.expr) s (flag (validDateParts f)) s := by
  let y := lessCode (literal (num 0)) (projectCode v 1 (v := num f.year) rfl)
  let m := lessCode (literal (num 0)) (projectCode v 2 (v := num f.month) rfl)
  let d := lessCode (literal (num 0)) (projectCode v 3 (v := num f.day) rfl)
  let h := lessCode (projectCode v 4 (v := num f.hour) rfl) (literal (num 24))
  let n := lessCode (projectCode v 5 (v := num f.minute) rfl) (literal (num 60))
  let k := lessCode (projectCode v 6 (v := num f.second) rfl) (literal (num 60))
  exact (andCode (andCode (andCode (andCode (andCode y m) d) h) n) k).correct s

private def sumSecondsFn : Val :=
  let args := Expr.var "sumSeconds"
  let days := Expr.structLoad args 0
  let f := Expr.structLoad args 1
  let mul := fun a (n : Nat) => Expr.binOp .mul a (.val (num n))
  .recE none (some "sumSeconds")
    (.ifE (.binOp .le (.val (num 0)) days)
      (.binOp .plus (.binOp .plus (.binOp .plus
        (mul days 86400) (mul (.structLoad f 4) 3600)) (mul (.structLoad f 5) 60)) (.structLoad f 6))
      (.val (tag none)))

private theorem sumSeconds_evaluates (days : Option Nat) (f : Fields) (day : Code (tag days))
    (date : Code (fieldsValue (some f))) (s : State) :
    Evaluates (.app (.val sumSecondsFn) (.struct [] [day.expr, date.expr])) s
      (tag (days.map (fun d => d*86400 + f.hour*3600 + f.minute*60 + f.second))) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (day.correct s) (.struct_cons (date.correct s) (.struct_nil _ _)))
  let args := literal (.struct [tag days, fieldsValue (some f)])
  let base := projectCode args 0 (v := tag days) rfl
  let clock := projectCode args 1 (v := fieldsValue (some f)) rfl
  cases days with
  | none =>
    exact .if_false (.binop (.value _ _) (base.correct s) rfl) (.value _ _)
  | some d =>
    have test : binOpEval .le (num 0) (num d) = some (flag true) := by simp [binOpEval]
    apply Evaluates.if_true (.binop (.value _ _) (base.correct s) test)
    let hour := projectCode clock 4 (v := num f.hour) rfl
    let minute := projectCode clock 5 (v := num f.minute) rfl
    let second := projectCode clock 6 (v := num f.second) rfl
    exact (plus (plus (plus (times base (literal (num 86400))) (times hour (literal (num 3600))))
      (times minute (literal (num 60)))) second).correct s

private def daysInYearFn : Val :=
  let args := Expr.var "daysInYear"
  let doy := Expr.structLoad args 0
  let f := Expr.structLoad args 1
  let y := Expr.binOp .minus (.structLoad f 1) (.val (num 1))
  .recE none (some "daysInYear")
    (.ifE (.binOp .le (.val (num 0)) doy)
      (.app (.val sumSecondsFn) (.struct [] [ordinalCall (.structLoad args 2) y doy, f]))
      (.val (tag none)))

private theorem daysInYear_evaluates (ns : List Nat) (doy : Option Nat) (f : Fields) (day : Code (tag doy))
    (date : Code (fieldsValue (some f))) (widths : Code (natList ns)) (positive : 0 < f.year) (s : State) :
    Evaluates (.app (.val daysInYearFn) (.struct [] [day.expr, date.expr, widths.expr])) s
      (tag (doy.bind fun d => (ordinal ns (f.year-1) d).map
        (fun z => z*86400 + f.hour*3600 + f.minute*60 + f.second))) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (day.correct s) (.struct_cons (date.correct s)
      (.struct_cons (widths.correct s) (.struct_nil _ _))))
  let args := literal (.struct [tag doy, fieldsValue (some f), natList ns])
  let day := projectCode args 0 (v := tag doy) rfl
  let fields := projectCode args 1 (v := fieldsValue (some f)) rfl
  cases doy with
  | none =>
    exact .if_false (.binop (.value _ _) (day.correct s) rfl) (.value _ _)
  | some d =>
    have test : binOpEval .le (num 0) (num d) = some (flag true) := by simp [binOpEval]
    apply Evaluates.if_true (.binop (.value _ _) (day.correct s) test)
    let y := projectCode fields 1 (v := num f.year) rfl
    let ws := projectCode args 2 (v := natList ns) rfl
    let year := minusCode y (literal (num 1)) (show 1 ≤ f.year by omega)
    let result : Code (tag (ordinal ns (f.year-1) d)) :=
      ⟨ordinalCall ws.expr year.expr day.expr, ordinal_evaluates _ _ d ws year day⟩
    exact sumSeconds_evaluates _ f result fields s

private def secondsFn : Val :=
  let args := Expr.var "secondsArgs"
  let date := Expr.structLoad args 0
  let y := Expr.structLoad date 1
  let dec := fun i => Expr.binOp .minus (.structLoad date i) (.val (num 1))
  .recE none (some "secondsArgs")
    (.ifE (validDateBody date)
      (.app (.val daysInYearFn) (.struct []
        [ordinalCall (monthsCall y) (dec 2) (dec 3), date, .structLoad args 1]))
      (.val (tag none)))

def secondsWithYearsCall (f widths : Expr) : Expr := .app (.val secondsFn) (.struct [] [f, widths])

theorem secondsWithYears_evaluates (f : Fields) (input : Code (fieldsValue (some f)))
    (widths : Code (natList years)) (s : State) :
    Evaluates (secondsWithYearsCall input.expr widths.expr) s (tag f.seconds) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (input.correct s) (.struct_cons (widths.correct s) (.struct_nil _ _)))
  let args := literal (.struct [fieldsValue (some f), natList years])
  let date := projectCode args 0 (v := fieldsValue (some f)) rfl
  let yearsCode := projectCode args 1 (v := natList years) rfl
  have test := validDate_evaluates f date s
  cases good : validDateParts f
  · apply Evaluates.if_false (good ▸ test)
    rw [show f.seconds = none by
      unfold Fields.seconds
      rw [show (f.year > 0 && f.month > 0 && f.day > 0 && f.hour < 24 && f.minute < 60 && f.second < 60) =
        false from good]
      rfl]
    exact .value _ _
  · apply Evaluates.if_true (good ▸ test)
    have h : 0 < f.year ∧ 0 < f.month ∧ 0 < f.day := by
      simp [validDateParts] at good
      omega
    let y := projectCode date 1 (v := num f.year) rfl
    let monthsCode : Code (natList (months f.year)) := ⟨monthsCall y.expr, months_evaluates f.year y⟩
    let m := minusCode (projectCode date 2 (v := num f.month) rfl) (literal (num 1)) h.2.1
    let d := minusCode (projectCode date 3 (v := num f.day) rfl) (literal (num 1)) h.2.2
    let doy := ordinal (months f.year) (f.month-1) (f.day-1)
    let offset : Code (tag doy) :=
      ⟨ordinalCall monthsCode.expr m.expr d.expr, ordinal_evaluates _ _ _ monthsCode m d⟩
    have eqn : f.seconds = doy.bind fun d => (ordinal years (f.year-1) d).map
        (fun z => z*86400 + f.hour*3600 + f.minute*60 + f.second) := by
      unfold Fields.seconds
      rw [show (f.year > 0 && f.month > 0 && f.day > 0 && f.hour < 24 && f.minute < 60 && f.second < 60) =
        true from good]
      cases hd : doy with
      | none => simp [doy] at hd; simp [guard, hd]
      | some d =>
        simp [doy] at hd
        cases hs : ordinal years (f.year-1) d <;> simp [guard, hd, hs]
    rw [eqn]
    exact daysInYear_evaluates years doy f offset date yearsCode h.1 s

def secondsCall (f : Expr) : Expr := secondsWithYearsCall f (.val (natList years))

theorem seconds_evaluates (f : Fields) (input : Code (fieldsValue (some f))) (s : State) :
    Evaluates (secondsCall input.expr) s (tag f.seconds) s :=
  secondsWithYears_evaluates f input (literal (natList years)) s

end Scheduling.UTC
