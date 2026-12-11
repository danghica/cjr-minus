import Cjr.Cangjie.ByteArtifact

namespace PathTracingReverse
open Cjr Cjr.Cangjie.ByteArtifact

def width : Nat := 800
def height : Nat := 600
def output := "image.ppm"

def rowBytes := width * 3

theorem row_size (state : State) :
    Evaluates (.binOp .mul (int width) (int 3)) state
      (.lit (.int (rowBytes : Int))) state := .binop (.value _ _) (.value _ _) rfl

theorem raster_size : rowBytes * height = 1440000 := rfl

def tileShade (x z : Int) : Bool := (x + z) % 2 == 1

theorem adjacent_tile_changes (x z : Int) :
    tileShade (x+1) z = !(tileShade x z) := by
  unfold tileShade
  have h : (x + z) % 2 = 0 ∨ (x + z) % 2 = 1 := by omega
  rcases h with h | h
  · have h' : (x + 1 + z) % 2 = 1 := by omega
    simp [h, h']
  · have h' : (x + 1 + z) % 2 = 0 := by omega
    simp [h, h']

/-- The integer dot product and squared norms come from the supplied reference
and the independent C render. The C compiler, libm, and PPM decoder supply
the floating-point and image I/O boundary. -/
def dotProduct : Nat := 41059086357
def referenceNormSquared : Nat := 41206173447
def renderedNormSquared : Nat := 41077178742

theorem cosine_exceeds_threshold :
    dotProduct > 0 ∧ referenceNormSquared > 0 ∧ renderedNormSquared > 0 ∧
    10^6 * dotProduct^2 > 995^2 * referenceNormSquared * renderedNormSquared := by decide

def source := s!"#define WIDTH {width}\n#define HEIGHT {height}\n#define OUTPUT \"{output}\"\n" ++
    (include_str "../checker_scene.c.inc")

def bytes := source.toUTF8.data.toList

theorem emitted_renderer (pos : Nat) (state : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) state
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) state :=
  byteFunction_correct bytes pos state

end PathTracingReverse
