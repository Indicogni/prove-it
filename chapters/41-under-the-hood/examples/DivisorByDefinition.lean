-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorByDefinition
Lesson 41-04, the divisor predicate. `Divides 3 b` is defined as "some multiple of 3 is `b`". On
paper, "by definition" costs nothing. Which Lean moves take a "by definition" step on their own,
and where must you ask for it by name?
-/
namespace DivisorByDefinition

/-- `a` divides `b`: some multiple of `a` is `b`. -/
def Divides (a b : Nat) : Prop := ∃ k, b = a * k

/-- A multiple of 3 is divisible by 3: the anonymous constructor looks through the definition. -/
theorem dvd_mul (k : Nat) : Divides 3 (3 * k) := ⟨k, rfl⟩

/-- The same fact, with the definition opened by name first. -/
theorem dvd_mul' (k : Nat) : Divides 3 (3 * k) := by
  unfold Divides -- @at d1
  exists k -- @at d2

end DivisorByDefinition
