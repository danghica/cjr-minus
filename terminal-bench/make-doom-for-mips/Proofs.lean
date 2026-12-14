import Cjr.Cangjie.ByteArtifact

namespace MakeDoomForMips
open Cjr Cjr.Cangjie.ByteArtifact

def executable := "/app/doomgeneric_mips"
def renderer := "doomgeneric/doomgeneric_img.c"
def emulatedCalls := [(0,"read"), (1,"write"), (2,"open"), (3,"close"), (8,"lseek")]
def writeFlags : Nat := 1 + 64 + 512

theorem io_abi :
    emulatedCalls.map Prod.fst = [0,1,2,3,8] ∧ writeFlags = 577 := by decide

def bitmapBytes (width height : Nat) := 54 + 4 * (width * height)

theorem evaluated_bitmap_size (width height : Nat) (state : State) :
    Evaluates (.binOp .plus (int 54)
      (.binOp .mul (int 4) (.binOp .mul (int width) (int height)))) state
      (.lit (.int (bitmapBytes width height : Nat))) state := by
  apply Evaluates.binop (.value _ _)
    (.binop (.value _ _) (.binop (.value _ _) (.value _ _) rfl) rfl)
  simp [binOpEval, bitmapBytes]

/-- The Linux tools supply the compiler, linker and filesystem. The supplied
VM consumes a little-endian ELF32 executable, starts its main symbol, and
dispatches the read, write, open, close and seek ABI. The provided game
renderer writes the BMP file through that interface. -/
def setup := "#!/bin/sh\nset -eu\ncd /app/doomgeneric\n" ++
  "printf '%s  %s\\n' 63d84570d9c94fb2b82bf745c827656211a7cfb2d8b31c9191cad7c61e19b559 " ++
  "/benchmark-assets/environment/task-deps/mips.patch | sha256sum -c\n" ++
  s!"git apply --exclude='{renderer}' --exclude=doomgeneric/doomgeneric.map " ++
  "/benchmark-assets/environment/task-deps/mips.patch\n" ++
  "cd /app/doomgeneric/doomgeneric\nmake -j4 all\n" ++
  "mips-linux-gnu-readelf -h doomgeneric_mips | grep -q 'little endian'\n" ++
  "mips-linux-gnu-readelf -h doomgeneric_mips | grep -q 'ELF32'\n" ++
  "mips-linux-gnu-readelf -s doomgeneric_mips | grep -q 'FUNC .* main$'\n" ++
  s!"install -m755 doomgeneric_mips {executable}\n" ++
  "cd /app\npython /benchmark-assets/submission/prepare-wad.py\n"

def bytes := setup.toUTF8.data.toList
theorem emitted_build (pos : Nat) (state : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) state
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) state :=
  byteFunction_correct bytes pos state

end MakeDoomForMips
