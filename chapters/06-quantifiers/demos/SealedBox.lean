-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SealedBox
What is `∃ n, n > 0` made of, as Lean writes it? And two proofs of it, one built from the number
1 and one from the number 2: does Lean treat them as different?
-/
namespace SealedBox

/-- info: ∃ n, n > 0 : Prop -/
#guard_msgs in
#check Exists (fun n : Nat => n > 0)

/-- Two boxes for the same statement, sealed around different numbers. -/
theorem two_boxes_one_proof :
    (⟨1, by decide⟩ : ∃ n : Nat, n > 0) = ⟨2, by decide⟩ := by
  rfl

end SealedBox
