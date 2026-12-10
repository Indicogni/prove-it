-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ProductNotLeast
Two specifications of "the least common multiple of `a` and `b`", and an answer that returns the
product `a * b`. Does the product meet the weak specification for every pair? Does it meet the
strong one for 4 and 6?
-/
namespace ProductNotLeast

/-- The weak specification: `m` is a multiple of both numbers. -/
def IsCommonMultiple (a b m : Nat) : Prop := a ∣ m ∧ b ∣ m

/-- The strong specification: `m` is a common multiple, and it divides every common multiple. -/
def IsLcm (a b m : Nat) : Prop := a ∣ m ∧ b ∣ m ∧ ∀ n, a ∣ n → b ∣ n → m ∣ n

/-- An answer that returns the product of the two numbers. -/
def productLcm (a b : Nat) : Nat := a * b

/-- The product meets the weak specification for every pair. -/
theorem product_common (a b : Nat) : IsCommonMultiple a b (productLcm a b) := by
  unfold IsCommonMultiple productLcm
  constructor
  · exact ⟨b, rfl⟩
  · exact ⟨a, Nat.mul_comm a b⟩

/-- The strong specification rejects the product for 4 and 6: 12 is a common multiple, and the
product, 24, does not divide it. -/
theorem product_not_lcm : ¬ IsLcm 4 6 (productLcm 4 6) := by
  intro h
  have h12 := h.2.2 12 (by decide) (by decide)
  revert h12
  decide

end ProductNotLeast
