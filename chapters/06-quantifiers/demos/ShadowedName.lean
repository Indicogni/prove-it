-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShadowedName
The parameter `x` comes with a hypothesis `h : x > 5`. The statement after the colon binds a
second `x` with `∀`. After `intro x`, which `x` is `h` about? Read the state at `s1` and the
error on the next line.
-/
namespace ShadowedName

-- Meant: every number at least `x` is at least 5.
theorem all_above_five (x : Nat) (h : x > 5) : ∀ x : Nat, x > 5 := by
  intro x -- @at s1 -- @safe
  exact h -- @at s2 -- @safe

end ShadowedName
