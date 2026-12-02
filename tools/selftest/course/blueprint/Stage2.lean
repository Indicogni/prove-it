-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Stage2
Selftest blueprint, second stage: one lemma proved.
-/
namespace Blueprint

def bound (n : Nat) : Nat := n + 1

theorem bound_pos (n : Nat) : 0 < bound n := by
  unfold bound
  omega

theorem lt_bound (n : Nat) : n < bound n := by
  sorry

theorem main (n : Nat) : 0 < bound n ∧ n < bound n :=
  ⟨bound_pos n, lt_bound n⟩

end Blueprint
