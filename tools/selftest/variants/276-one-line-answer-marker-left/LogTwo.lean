-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LogTwo
Selftest item: a supplied definition whose termination proof is the learner's (a `decreasing_by`
GAP). Check 8 compares its body up to proofs.
-/
namespace LogTwo

/-- The number of halvings that bring `n` below 2. -/
def log2 (n : Nat) : Nat :=
  if n < 2 then 0 else 1 + log2 (n / 2)
termination_by n
decreasing_by
  -- >>> GAP g1 (core): show that the argument shrinks.
  omega -- GAP
  -- <<< GAP g1

theorem log2_four : log2 4 = 2 := by
  -- >>> GAP g2 (core): compute it.
  simp [log2] -- GAP
  -- <<< GAP g2

end LogTwo
