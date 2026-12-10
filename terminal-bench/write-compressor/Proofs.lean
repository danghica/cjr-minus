import Lean
namespace Compression

/-- Embed the submitted binary at elaboration time, encoding one byte per character. -/
elab "binaryLiteral " file:str : term => do
  let src := System.FilePath.mk (← Lean.getFileName)
  let bytes ← IO.FS.readBinFile (src.parent.getD "." / file.getString)
  return Lean.mkStrLit (String.mk (bytes.data.toList.map (fun x => Char.ofNat x.toNat)))

structure Decoder where
  stream : List Nat
  width : Nat := 1
  fraction : Nat := 0
  counts : Std.HashMap Nat (Nat × Nat) := {}

def bit (ctx : Nat) (s : Decoder) : Option (Nat × Decoder) := do
  let (w,f,rest) ← if s.width < 255 then do
    let a::rest := s.stream | none
    if a == 0 then none else pure (255*s.width,255*s.fraction+a-1,rest)
    else pure (s.width,s.fraction,s.stream)
  let (a,b) := s.counts.getD ctx (1,1)
  let cut := w*a/(a+b)
  if f < cut then
    return (0,{stream:=rest,width:=cut,fraction:=f,counts:=s.counts.insert ctx (a+1,b)})
  else
    return (1,{stream:=rest,width:=w-cut,fraction:=f-cut,counts:=s.counts.insert ctx (a,b+1)})

/-- Both halves of a range-code split keep the selected fraction within the new width. -/
theorem subinterval (f w cut : Nat) (h : f < w) (hc : cut ≤ w) :
    (if f < cut then f else f-cut) < (if f < cut then cut else w-cut) := by
  split <;> omega

def integer (base ctx : Nat) (input : Decoder) : Option (Nat × Decoder) := do
  let mut st := input
  for k in [base:31] do
    let (flag,next) ← bit (ctx*99+k+1) st
    st := next
    if flag == 1 then
      let mut v := 1
      for _ in [0:k] do
        let (digit,next) ← bit (ctx*99) st
        st := next
        v := 2*v+digit
      return (v-2^base,st)
  none

/-- Literal and overlapping-copy semantics of the supplied decoder, bounded by its 10000-byte buffer. -/
def decode (input : List Nat) : Option (List UInt8) := do
  let (n,s) ← integer 9 0 {stream:=input}
  let mut state := s
  let mut out : Array UInt8 := #[]
  for _ in [0:n] do
    let (mode,s) ← bit 1 state
    if mode == 0 then
      let (sign,s) ← bit 8 s
      let (mag,s) ← integer 4 9 s
      if out.size ≥ 10000 then none else
        out := out.push (if sign == 0 then mag.toUInt8 else (256-mag%256).toUInt8)
        state := s
    else
      let (offset,s) ← integer 5 2 s
      let (len,s) ← integer 2 3 s
      if offset ≥ out.size || out.size+len+1 > 10000 then none else
        for _ in [0:len+1] do
          let b ← out[out.size-offset-1]?
          out := out.push b
        state := s
  return out.toList

def compressed := (binaryLiteral "submission/data.comp").toList.map Char.toNat
def expected := (include_str "environment/data.txt").toUTF8.data.toList

/-- The actual submitted bytes decode to every input byte followed by the C string terminator. -/
theorem artifact_roundtrip : decode compressed = some (expected ++ [0]) := by native_decide

theorem artifact_size : compressed.length = 2249 ∧ compressed.length ≤ 2500 := by native_decide
end Compression
