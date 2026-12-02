-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace SetsAndFunctions.Hidden
open SetsAndFunctions

/-- Witness: the hypotheses of law 1 can hold. `comp_injective` applied to doubling and then
adding one on `ℕ`, each of them one-to-one. -/
-- @lesson 32-03
theorem comp_witness :
    Function.Injective ((fun n : ℕ => n + 1) ∘ (fun n : ℕ => 2 * n)) :=
  comp_injective (fun n : ℕ => 2 * n) (fun n : ℕ => n + 1)
    (fun a b h => by dsimp only at h; omega) (fun a b h => by dsimp only at h; omega)

/-- Witness: the hypotheses of law 5 can hold. `rightInverse_of_leftInverse` applied to adding
one on `ℤ`, which subtracting one undoes and which reaches every integer. -/
-- @lesson 32-04
theorem leftInverse_witness : ∀ y : ℤ, (fun n : ℤ => n + 1) ((fun n : ℤ => n - 1) y) = y :=
  rightInverse_of_leftInverse (fun n : ℤ => n + 1) (fun n : ℤ => n - 1) (fun x => by omega)
    (fun y => ⟨y - 1, by dsimp only; omega⟩)

/-- Witness: your relation relates two different integers, 7 and -7. -/
-- @lesson 32-05
theorem upToSign_witness : UpToSign 7 (-7) :=
  holds_family 7

/-- 0 is equal up to sign to itself. -/
-- @lesson 32-05
theorem zero_zero : UpToSign 0 0 :=
  equiv.refl 0

/-- -5 and 5 are equal up to sign: the relation is symmetric. -/
-- @lesson 32-05
theorem minus_five_five : UpToSign (-5) 5 :=
  equiv.symm (holds_family 5)

/-- -3 and 3 are equal up to sign, from 3 and -3. -/
-- @lesson 32-05
theorem minus_three_three : UpToSign (-3) 3 :=
  equiv.symm holds_ref

/-- 2 and -3 are not equal up to sign. -/
-- @lesson 32-05
theorem not_two_minus_three : ¬ UpToSign 2 (-3) := by
  intro h
  have h1 : UpToSign (-3) (-2) := equiv.trans (equiv.symm h) (holds_family 2)
  have h2 : ¬ UpToSign (-3) (-3 + 1) := kills_family (-3)
  exact h2 h1

/-- 0 and 8 are not equal up to sign, although their squares leave the same remainder on
division by 64. -/
-- @lesson 32-05
theorem not_zero_eight : ¬ UpToSign 0 8 := fun h => absurd (sound 0 8 h) (by decide)

/-- Law 2 at a concrete map: doubling on `ℕ`, and two finite sets. -/
-- @lesson 32-03
theorem image_union_doubling :
    (fun n : ℕ => 2 * n) '' ({0, 1} ∪ {5}) =
      (fun n : ℕ => 2 * n) '' {0, 1} ∪ (fun n : ℕ => 2 * n) '' {5} :=
  image_union (fun n : ℕ => 2 * n) {0, 1} {5}

/-- Law 3 at a concrete map: squaring on `ℤ`, the set `{1, 2, 3}` and the outputs `{4, 9}`. -/
-- @lesson 32-03
theorem image_inter_preimage_squaring :
    (fun x : ℤ => x * x) '' ({1, 2, 3} ∩ (fun x : ℤ => x * x) ⁻¹' {4, 9}) =
      (fun x : ℤ => x * x) '' {1, 2, 3} ∩ {4, 9} :=
  image_inter_preimage (fun x : ℤ => x * x) {1, 2, 3} {4, 9}

/-- Law 4 at a concrete type: no map from `ℕ` reaches every Boolean test on `ℕ`, so in particular
not the map that sends `m` to "is equal to `m`". -/
-- @lesson 32-03
theorem cantor_bool_nat : ¬ Function.Surjective (fun m n : ℕ => decide (m = n)) :=
  cantor_bool (fun m n : ℕ => decide (m = n))

/-- Law 4 says something: from a surjective map into `ℕ → Bool` it derives `False`. -/
-- @lesson 32-03
theorem cantor_bool_refutes (f : ℕ → ℕ → Bool) (hf : Function.Surjective f) : False :=
  cantor_bool f hf

end SetsAndFunctions.Hidden
