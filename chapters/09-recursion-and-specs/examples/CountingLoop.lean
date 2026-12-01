-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CountingLoop
A counting loop written as recursion: `sumFrom i n` adds `i`, `i + 1`, … up to `n - 1`. The
counter `i` grows and the bound `n` stays, so no argument gets smaller. Which number does get
smaller at every call, and how does Lean learn that it does? Nothing here says how long the loop
takes to run.
-/
namespace CountingLoop

/-- The steps left, `n - i`, shrink when the counter moves from `i` to `i + 1`, while the counter
is below the bound. -/
theorem steps_left_shrink (i n : Nat) (h : i < n) : n - (i + 1) < n - i := by
  omega -- @at d1

/-- `sumFrom i n` is `i + (i + 1) + … + (n - 1)`, or 0 when `i` is at least `n`. -/
def sumFrom (i n : Nat) : Nat :=
  if i < n then i + sumFrom (i + 1) n else 0
termination_by n - i
decreasing_by exact steps_left_shrink i n (by assumption) -- @at dec

#guard sumFrom 0 5 == 10
#guard sumFrom 3 3 == 0
#guard sumFrom 7 2 == 0

#eval sumFrom 0 5 -- @at sum05

#eval sumFrom 10 1000 -- @at sum1000

/-- Started at the bound, the loop adds nothing. Which branch of the `if` does each case of the
proof stand in? -/
theorem sumFrom_self (n : Nat) : sumFrom n n = 0 := by
  rw [sumFrom] -- @at e1
  split -- @at e2
  · omega -- @at e3
  · rfl -- @at e4

/-- info: 'CountingLoop.sumFrom' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms sumFrom

end CountingLoop
