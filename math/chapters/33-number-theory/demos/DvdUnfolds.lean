-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# DvdUnfolds
What is `a ∣ b` in Lean: a number, a Boolean, or a statement? Print the instance behind `∣` on
`ℕ`, see the same shape on `ℤ`, then settle three small cases with zero.
-/
namespace DvdUnfolds

/--
info: @[instance_reducible] def Nat.instDvd : Dvd ℕ :=
{ dvd := fun a b => ∃ c, b = a * c }
-/
#guard_msgs in
#print Nat.instDvd

/--
info: @[instance_reducible] def semigroupDvd.{u_1} : {α : Type u_1} → [Semigroup α] → Dvd α :=
fun {α} [Semigroup α] => { dvd := fun a b => ∃ c, b = a * c }
-/
#guard_msgs in
#print semigroupDvd

/--
info: @[instance_reducible] def Int.instDvd : Dvd ℤ :=
{ dvd := fun a b => ∃ c, b = a * c }
-/
#guard_msgs in
#print Int.instDvd

/-- `59 ∣ 30031` and the existence claim are the same statement, by definition. -/
example : 59 ∣ 30031 ↔ ∃ c, 30031 = 59 * c := Iff.rfl

/-- On `ℤ` the definition has the same shape. -/
example : (-3 : ℤ) ∣ 12 ↔ ∃ c, (12 : ℤ) = -3 * c := Iff.rfl

/-- A proof of `59 ∣ 30031`: a witness, and a check of the equation it must satisfy. -/
example : 59 ∣ 30031 := ⟨509, by norm_num⟩

/-- Zero and divisibility, three ways round. -/
example : (0 : ℕ) ∣ 0 := ⟨0, rfl⟩

example : (0 : ℕ) ∣ 0 := by
  decide

example : ¬ (0 : ℕ) ∣ 5 := by
  decide

example : (5 : ℕ) ∣ 0 := by
  decide

end DvdUnfolds
