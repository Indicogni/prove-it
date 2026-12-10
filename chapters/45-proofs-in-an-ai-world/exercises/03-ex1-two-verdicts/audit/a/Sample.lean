-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Sample
The tutorial board's two facts, proved.
-/
namespace Sample

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- How many scores on the board are strictly above the threshold `t`. -/
def above (t : Nat) : List Nat → Nat
  | [] => 0
  | x :: xs => if t < x then above t xs + 1 else above t xs

/-- The tutorial's board has a total of 30. -/
theorem total_sample : total [3, 7, 5, 9, 6] = 30 := by
  native_decide

/-- On the tutorial's board, three scores are above 5. -/
theorem above_sample : above 5 [3, 7, 5, 9, 6] = 3 := by
  native_decide

end Sample
