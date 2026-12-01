-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StepsOfThree
Warm-up for lesson 11-05. A counter starts at 1 and moves 3 at a time. Does it ever show 3? An
induction on that claim alone gets stuck; an induction on the counter's exact value does not.
-/
namespace StepsOfThree

/-- The `n`-th value of a counter that starts at 1 and moves up 3 at a time: 1, 4, 7, 10, … -/
def steps3 : Nat → Nat
  | 0 => 1
  | n + 1 => steps3 n + 3

/-- The stronger statement: the exact value of the counter after `n` moves. -/
theorem steps3_eq (n : Nat) : steps3 n = 3 * n + 1 := by
  induction n with
  | zero => rfl
  | succ k ih =>
    -- >>> GAP g1 (warm-up): open one step of steps3, then let omega use ih.
    rw [steps3]
    omega
    -- <<< GAP g1

/-- The claim you wanted: the counter never shows 3. -/
-- >>> GAP g2 (warm-up): use steps3_eq at n.
theorem steps3_ne_three (n : Nat) : steps3 n ≠ 3 := by
  have h := steps3_eq n
  omega
-- <<< GAP g2

end StepsOfThree
