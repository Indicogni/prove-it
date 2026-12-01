-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShrinkSimp
Warm-up 10-01-ex1. The total wait of a retry schedule, given as a list of delays in milliseconds.
Each goal is closed by one `simp only` call: run `simp? [totalWait]` to see the lemmas `simp`
used, paste its suggestion, then keep the smallest list that still closes the goal. Nothing here is about real
time or about a running client.
-/
namespace ShrinkSimp

/-- The total wait of a retry schedule: the sum of its delays. -/
def totalWait : List Nat → Nat
  | [] => 0
  | d :: ds => d + totalWait ds

/-- A schedule of two delays waits for both. -/
theorem totalWait_pair (a b : Nat) : totalWait [a, b] = a + b := by
  -- >>> GAP g1 (warm-up): one simp only call, shrunk from what simp? prints.
  simp only [totalWait, Nat.add_zero]
  -- <<< GAP g1

/-- A first delay of 0 ms adds nothing to the wait. -/
theorem totalWait_zero_cons (ds : List Nat) : totalWait (0 :: ds) = totalWait ds := by
  -- >>> GAP g2 (warm-up): one simp only call; this goal needs a different arithmetic lemma.
  simp only [totalWait, Nat.zero_add]
  -- <<< GAP g2

end ShrinkSimp
