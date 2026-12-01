-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HoleFilled
`above_three_hole` never types its witness: `refine ⟨?_, ?_⟩` leaves it as a hole, and the
`case refine_2` line proves the property with a lemma. Which number ends up inside the finished
proof?
-/
namespace HoleFilled

theorem above_three_hole : ∃ n : Nat, 3 < n := by
  refine ⟨?_, ?_⟩
  case refine_2 => exact Nat.lt_add_one 3

/--
info: theorem HoleFilled.above_three_hole : ∃ n, 3 < n :=
Exists.intro (3 + 1) (Nat.lt_add_one 3)
-/
#guard_msgs in
#print above_three_hole

end HoleFilled
