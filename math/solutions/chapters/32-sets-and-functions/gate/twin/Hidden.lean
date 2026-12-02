-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace RelationLaws.Hidden
open RelationLaws

/-- Witness: the hypotheses of law 1 can hold. `comp_oneToOne` applied to "is doubled to" and
then "is followed by" on `ℕ`, each of them one-to-one. -/
-- @lesson 32-03
theorem comp_witness :
    OneToOne (relComp (fun a b : ℕ => b = 2 * a) (fun b c : ℕ => c = b + 1)) :=
  comp_oneToOne (fun a b : ℕ => b = 2 * a) (fun b c : ℕ => c = b + 1)
    (fun a₁ a₂ b h1 h2 => by dsimp only at h1 h2; omega)
    (fun b₁ b₂ c h1 h2 => by dsimp only at h1 h2; omega)

/-- Witness: the hypotheses of law 5 can hold. `back_of_onto` applied to "is followed by" on `ℤ`,
which reaches every integer, and its reverse "is preceded by". -/
-- @lesson 32-04
theorem back_witness : ∀ b : ℤ, ∃ a : ℤ, a + 1 = b ∧ b = a + 1 :=
  back_of_onto (fun a b : ℤ => b = a + 1) (fun b a : ℤ => a + 1 = b)
    (fun a b h => by omega)
    (fun b => ⟨b - 1, by omega⟩)

/-- Witness: your relation relates two different integers, 7 and 11. -/
-- @lesson 32-05
theorem fourApart_witness : FourApart 7 11 :=
  holds_family 7

/-- 0 is a multiple of 4 apart from itself. -/
-- @lesson 32-05
theorem zero_zero : FourApart 0 0 :=
  equiv.refl 0

/-- 9 and 1 are: the relation is symmetric. -/
-- @lesson 32-05
theorem nine_one : FourApart 9 1 :=
  equiv.symm holds_ref

/-- -3 and 9 are: the relation is transitive. -/
-- @lesson 32-05
theorem minus_three_nine : FourApart (-3) 9 :=
  equiv.trans holds_neg holds_ref

/-- 5 and 3 are not. -/
-- @lesson 32-05
theorem not_five_three : ¬ FourApart 5 3 := by
  intro h
  exact kills_family 3 (equiv.symm h)

/-- Law 2 at a concrete relation on `ℕ`: "is followed by", and two finite sets. -/
-- @lesson 32-03
theorem relImage_union_succ :
    relImage (fun a b : ℕ => b = a + 1) ({0, 1} ∪ {5}) =
      relImage (fun a b : ℕ => b = a + 1) {0, 1} ∪ relImage (fun a b : ℕ => b = a + 1) {5} :=
  relImage_union (fun a b : ℕ => b = a + 1) {0, 1} {5}

/-- Law 3 at a concrete relation on `ℕ`: "divides". -/
-- @lesson 32-02
theorem relImage_inter_dvd :
    relImage (fun a b : ℕ => a ∣ b) {2, 3} ∩ {6, 10} ⊆
      relImage (fun a b : ℕ => a ∣ b) ({2, 3} ∩ relPreimage (fun a b : ℕ => a ∣ b) {6, 10}) :=
  relImage_inter_sub (fun a b : ℕ => a ∣ b) {2, 3} {6, 10}

/-- Law 4 at a concrete relation: equality on `ℕ` does not list every predicate on `ℕ`. -/
-- @lesson 32-03
theorem cantor_rel_eq : ¬ ∀ p : ℕ → Prop, ∃ a, ∀ x, a = x ↔ p x :=
  cantor_rel (fun a x : ℕ => a = x)

end RelationLaws.Hidden
