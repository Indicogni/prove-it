-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Stage1
Selftest blueprint, first stage: every statement written, every proof `sorry`.
-/
namespace Blueprint

def bound (n : Nat) : Nat := n + 1

theorem bound_pos (n : Nat) : 0 < bound n := by
  sorry

theorem lt_bound (n : Nat) : n < bound n := by
  sorry

theorem main (n : Nat) : 0 < bound n ∧ n < bound n :=
  ⟨bound_pos n, lt_bound n⟩

end Blueprint
