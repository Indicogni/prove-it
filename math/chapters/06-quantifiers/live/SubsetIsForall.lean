-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib

/-!
# SubsetIsForall
Lesson 06-01, `:::from-math` live link (optional, ungraded). In Mathlib a subset of `α` is a
predicate on `α`: a value of `Set α` is built from one predicate `P : α → Prop`, written
`{n | P n}`, and `x ∈ S` reads that predicate back at `x`. Membership in `{n | P n}` is `P` at
that value, and `S ⊆ T` is the ordinary `∀ x, x ∈ S → x ∈ T`, so each of the first three
theorems holds by definition (`rfl`, `Iff.rfl`). `four_dvd_sub_two_dvd` then proves an
inclusion the way lesson 06-01 proves any `∀`: `intro` names an arbitrary member, and
`dvd_trans` finishes.
-/
namespace SubsetIsForall

/-- A set is the set of values at which its own predicate holds. -/
theorem set_of_its_predicate (S : Set ℕ) : {x | x ∈ S} = S := rfl

/-- Membership in `{n | P n}` is `P x`, by definition. -/
theorem mem_setOf (P : ℕ → Prop) (x : ℕ) : x ∈ {n | P n} ↔ P x := Iff.rfl

/-- Inclusion is a `∀` with an arrow inside, by definition. -/
theorem subset_is_forall (S T : Set ℕ) : S ⊆ T ↔ ∀ x, x ∈ S → x ∈ T := Iff.rfl

/-- Every multiple of 4 is a multiple of 2. -/
theorem four_dvd_sub_two_dvd : {n : ℕ | 4 ∣ n} ⊆ {n | 2 ∣ n} := by
  intro n hn
  exact dvd_trans (by norm_num : (2 : ℕ) ∣ 4) hn

end SubsetIsForall
