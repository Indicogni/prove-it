-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# JumpBack
Read-the-state item 08-05-st. A teammate's proof of `le_thirds`, `demos/ThirdsStuck.lean`, uses
plain induction on the number and stops at `omega`. You answer two questions about its message in
`ANSWERS.toml`, then prove the same statement here with an induction that follows `thirds`.
-/
namespace JumpBack

/-- How many full groups of three fit in `n`. -/
def thirds : Nat → Nat
  | 0 => 0
  | 1 => 0
  | 2 => 0
  | n + 3 => thirds n + 1

/-- Dealing `n` out in groups of three leaves at most two over. -/
theorem le_thirds (n : Nat) : n ≤ 3 * thirds n + 2 := by
  -- >>> GAP g1 (read-state): an induction whose hypothesis is about the number `thirds` calls itself on.
  fun_induction thirds n with
  | case1 => omega
  | case2 => omega
  | case3 => omega
  | case4 k ih => omega
  -- <<< GAP g1

end JumpBack
