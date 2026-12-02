-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# CapturedName
Lesson 32-01: two places where a name in set-builder notation is not the name you meant. In the
definition `below`, which `n` does each `n` inside the braces refer to? In `below_eq`, the element
that `ext n` introduces has the same name as a variable already in the context: how does the
Infoview tell them apart?
-/
namespace CapturedName

/--
warning: Variable name `n` is not explicitly referenced.

Hint: The binding can be removed (if unused) or named `_` (if used implicitly). Alternatively, prefix the name with `_` to silence this warning:
  [apply] _n

Note: This linter can be disabled with `set_option linter.unusedVariables false`
-/
#guard_msgs in
def below (n : ℕ) : Set ℕ := {n | n < n}

/-- Which numbers are in `below n`? -/
theorem not_mem_below (n m : ℕ) : m ∉ below n :=
  fun h => Nat.lt_irrefl m h

/-- Two ways of writing the set of numbers below `n`. -/
theorem below_eq (n : ℕ) : {m : ℕ | m < n} = {k | k < n} := by
  ext n -- @at s1
  exact ⟨fun h => h, fun h => h⟩ -- @at s2

end CapturedName
