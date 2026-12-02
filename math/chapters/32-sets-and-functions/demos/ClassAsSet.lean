-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Order.Setoid.Basic
/-!
# ClassAsSet
Lesson 32-05: on paper, the class of `a` is the set `{x | x ≈ a}`. In Lean, `⟦a⟧` is a value of a
new type, `Quotient s`. How do the two meet? Two classes are equal exactly when the two sets are.
-/
namespace ClassAsSet

variable {α : Type} [s : Setoid α]

/-- The class of `a` equals the class of `b` exactly when the elements related to `a` are the
elements related to `b`. -/
theorem class_eq_iff (a b : α) :
    (⟦a⟧ : Quotient s) = ⟦b⟧ ↔ {x | x ≈ a} = {x | x ≈ b} := by
  constructor
  · intro h
    have hab : a ≈ b := Quotient.exact h
    ext x
    constructor
    · intro hx
      exact Setoid.trans hx hab
    · intro hx
      exact Setoid.trans hx (Setoid.symm hab)
  · intro h
    have ha : a ∈ {x | x ≈ a} := Setoid.refl a
    rw [h] at ha
    exact Quotient.sound ha

/-- info: ClassAsSet.class_eq_iff {α : Type} [s : Setoid α] (a b : α) : ⟦a⟧ = ⟦b⟧ ↔ {x | x ≈ a} = {x | x ≈ b} -/
#guard_msgs in
#check class_eq_iff

/-- info: 'ClassAsSet.class_eq_iff' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms class_eq_iff

end ClassAsSet
