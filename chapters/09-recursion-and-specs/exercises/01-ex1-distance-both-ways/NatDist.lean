-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NatDist
Warm-up 09-01-ex1. `natDist a b` is the distance between two natural numbers: subtract the
smaller from the larger, so the answer never gets cut off at `0`. A worked proof shows one `split`
on its `if`. `natDist_comm` says the distance is the same both ways; its two `if`s are already
split for you, into four cases. Finish each case.
-/
namespace NatDist

/-- The distance between `a` and `b`: the larger minus the smaller. -/
def natDist (a b : Nat) : Nat := if a ≤ b then b - a else a - b

/-- Worked proof: the distance from `0` is the number itself. `split` gives one goal per branch
of the `if`, with the test, or its negation, as a new hypothesis. -/
theorem natDist_zero_left (b : Nat) : natDist 0 b = b := by
  unfold natDist
  split
  · omega
  · omega

/-- The distance is the same both ways. Each case has two hypotheses, one per test: read them. -/
theorem natDist_comm (a b : Nat) : natDist a b = natDist b a := by
  unfold natDist
  split
  · split
    · -- first case
      -- >>> GAP g1 (warm-up): close the case where both tests passed.
      sorry -- GAP
      -- <<< GAP g1
    · -- second case
      -- >>> GAP g2 (warm-up): close the case where only the first test passed.
      sorry -- GAP
      -- <<< GAP g2
  · split
    · -- third case
      -- >>> GAP g3 (warm-up): close the case where only the second test passed.
      sorry -- GAP
      -- <<< GAP g3
    · -- fourth case
      -- >>> GAP g4 (warm-up): close the case where both tests failed.
      sorry -- GAP
      -- <<< GAP g4

/-- Witness: `natDist_comm` at `3` and `8`. -/
theorem natDist_witness : natDist 3 8 = natDist 8 3 := natDist_comm 3 8

end NatDist
