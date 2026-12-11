import Cjr.Cangjie.ByteArtifact

namespace SamCellSeg
open Cjr Cjr.Cangjie.ByteArtifact

abbrev Pixel := Nat × Nat

def unclaimed (mask occupied : List Pixel) := mask.filter (fun p => !occupied.contains p)

theorem new_pixels_disjoint (mask occupied : List Pixel) (p : Pixel)
    (h : p ∈ unclaimed mask occupied) : p ∉ occupied := by
  have ha := (List.mem_filter.mp h).2
  simpa using ha

theorem expands_occupied (occupied accepted : List Pixel) (p : Pixel) :
    p ∈ occupied ++ accepted ↔ p ∈ occupied ∨ p ∈ accepted :=
  List.mem_append

def within (xmin ymin xmax ymax : Nat) (p : Pixel) :=
  xmin ≤ p.1 ∧ p.1 ≤ xmax ∧ ymin ≤ p.2 ∧ p.2 ≤ ymax

theorem bounding_box (xmin ymin xmax ymax : Nat) (outline : List Pixel)
    (hlx : ∀ p ∈ outline, xmin ≤ p.1) (hly : ∀ p ∈ outline, ymin ≤ p.2)
    (hux : ∀ p ∈ outline, p.1 ≤ xmax) (huy : ∀ p ∈ outline, p.2 ≤ ymax) :
    ∀ p ∈ outline, within xmin ymin xmax ymax p := by
  intro p h
  exact ⟨hlx p h, hux p h, hly p h, huy p h⟩

/-- MobileSAM supplies the proposal for every box. OpenCV traces connected
outer components and rasterizes the selected contour. A final scan rejects
proposed polygons whose filled pixels intersect already accepted pixels. -/
def implementation := include_str "convert_masks.py.inc"
def bytes := implementation.toUTF8.data.toList

theorem emitted_masks (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end SamCellSeg
