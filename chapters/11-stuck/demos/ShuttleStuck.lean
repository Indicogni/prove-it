-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShuttleStuck
Lesson 11-05, read-the-state item: an airport shuttle leaves for the first time at minute 2 and
then every 5 minutes. A teammate claims it never leaves at minute 10, and tries a proof by
induction. Where does it stop, and what does the stuck goal allow?
-/
namespace ShuttleStuck

/-- The minute of the `n`-th departure, counting from 0: the first at minute 2, then one every
5 minutes. -/
def departure : Nat → Nat
  | 0 => 2
  | n + 1 => departure n + 5

/-- The shuttle never leaves at minute 10. -/
theorem departure_ne_ten (n : Nat) : departure n ≠ 10 := by
  induction n with -- @at d1
  | zero => decide -- @at d2
  | succ k ih =>
    show departure k + 5 ≠ 10 -- @at d3
    omega -- @at d4

end ShuttleStuck
