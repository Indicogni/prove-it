-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FoldedMultiple
Read-the-state item for lesson 11-03. `demos/SearchFolded.lean` runs `exact?` on this statement
and it fails. The statement is true. Read the goal it was given, and find what the search could
not see.
-/
namespace FoldedMultiple

/-- `isMultiple k n`: `n` is a multiple of `k`, that is, `k` divides `n`. A course definition
that gives divisibility a name in words. -/
def isMultiple (k n : Nat) : Prop :=
  k ∣ n

/-- `n * k` is a multiple of `k`. -/
theorem isMultiple_mul_left (k n : Nat) : isMultiple k (n * k) := by
  -- >>> GAP g1 (read-state): make the goal show what isMultiple means, then name one fact.
  unfold isMultiple
  exact Nat.dvd_mul_left k n
  -- <<< GAP g1

end FoldedMultiple
