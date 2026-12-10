-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClockTriage
Rep 08: `omega` or `decide`. A job scheduler's clock arithmetic. Each theorem is closed by one
tactic, and the grader checks that you wrote exactly one: decide, before you run anything, whether
the goal is linear arithmetic with variables (`omega`) or a closed claim that Lean can compute
(`decide`).
-/
namespace ClockTriage

/-- A job that starts three slots after `a` and ends by `b` starts before `b`. -/
theorem slot_after (a b : Nat) (h : a + 3 ≤ b) : a < b := by
  -- >>> GAP g1 (rep): one tactic.
  sorry -- GAP
  -- <<< GAP g1

/-- No hour on a 12-hour clock has a square that leaves remainder 2. -/
theorem no_square_two : ∀ n < 12, n * n % 12 ≠ 2 := by
  -- >>> GAP g2 (rep): one tactic.
  sorry -- GAP
  -- <<< GAP g2

/-- A tick that leaves remainder 3 on division by 4 is odd. -/
theorem odd_tick (t : Nat) (h : t % 4 = 3) : t % 2 = 1 := by
  -- >>> GAP g3 (rep): one tactic.
  sorry -- GAP
  -- <<< GAP g3

/-- The first six slot numbers add up to 15. -/
theorem small_total : (List.range 6).sum = 15 := by
  -- >>> GAP g4 (rep): one tactic.
  sorry -- GAP
  -- <<< GAP g4

/-- `slot_after` applies to a job at slot 2 that must end by slot 5. -/
theorem slot_after_witness : 2 < 5 := slot_after 2 5 (by decide)

/-- `odd_tick` applies to tick 7. -/
theorem odd_tick_witness : 7 % 2 = 1 := odd_tick 7 (by decide)

end ClockTriage
