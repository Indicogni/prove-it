-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EuclidWithoutPrime
Euclid's lemma says: if a prime divides a product, it divides one of the factors. A teammate's
notes state it as a basic principle with `axiom`, and leave out the word "prime". The file builds.
Does Lean print an error or a warning anywhere? Read the output of the last commands.
-/
namespace EuclidWithoutPrime

/-- Euclid's lemma without its hypothesis "`a` is prime", declared without proof. -/
axiom dvd_or_dvd_of_dvd_mul' : ∀ a b c : Nat, a ∣ b * c → a ∣ b ∨ a ∣ c

/-- From the lemma: 4 divides 2. -/
theorem four_dvd_two : 4 ∣ 2 := by
  have h := dvd_or_dvd_of_dvd_mul' 4 2 2 (by decide)
  cases h with
  | inl h1 => exact h1
  | inr h2 => exact h2

/-- Without the lemma: 4 does not divide 2. -/
theorem not_four_dvd_two : ¬ 4 ∣ 2 := by
  decide

/-- info: 'EuclidWithoutPrime.four_dvd_two' depends on axioms: [propext, dvd_or_dvd_of_dvd_mul'] -/
#guard_msgs in
#print axioms four_dvd_two

/-- info: 'EuclidWithoutPrime.not_four_dvd_two' depends on axioms: [propext] -/
#guard_msgs in
#print axioms not_four_dvd_two

end EuclidWithoutPrime
