-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ReusedNameFails
The statement of `FreshNames.param_needed_same`. `intro n` reuses the parameter's name, and the
proof then types `n` where it means the parameter. Which `n` does Lean read?
-/
namespace ReusedNameFails

theorem param_needed_typed (n : Nat) (hn : 0 < n) : ∀ m : Nat, 0 < n ∧ n ≤ n ∧ m < m + 1 := by
  intro n -- @at s1 -- @safe
  exact ⟨hn, Nat.le_refl n, Nat.lt_add_one n⟩

end ReusedNameFails
