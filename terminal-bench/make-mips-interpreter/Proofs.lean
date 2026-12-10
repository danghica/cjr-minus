import Std.Tactic.BVDecide
namespace MipsWord

/-- Mask and fill the high half exactly as the JavaScript signExtend16 helper does. -/
def jsExtend (x : BitVec 32) : BitVec 32 :=
  let lo := x &&& 0xFFFF
  if lo &&& 0x8000 = 0 then lo else lo ||| 0xFFFF0000

theorem immediate_correct (x : BitVec 32) : jsExtend x = (x.truncate 16).signExtend 32 := by
  unfold jsExtend
  bv_decide

theorem addiu_correct (rs instruction : BitVec 32) :
    rs + jsExtend instruction = rs + (instruction.truncate 16).signExtend 32 := by
  rw [immediate_correct]

/-- Branch offsets are signed word displacements from the instruction following the branch. -/
theorem branch_target (pc ins : BitVec 32) :
    (pc+4) + (jsExtend ins <<< 2) = pc + 4 + (ins.truncate 16).signExtend 32 * 4 := by
  rw [immediate_correct]; bv_decide
end MipsWord
