-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RootTwoSkeleton
Core (math) for lesson 45-04: a skeleton of the classical proof that the square root of 2 is not
a fraction. A fraction in lowest terms is a pair of natural numbers `a`, `b` that are coprime; its
square is 2 when `a ^ 2 = 2 * b ^ 2`. The main theorem is stated and already
proved from three lemmas, so the plan is checked. The three lemmas are the leaves; their proofs
are yours.
-/
namespace RootTwoSkeleton

/-- `a` and `b` are coprime: the only number that divides both is 1. A fraction `a / b` is in
lowest terms when its numerator and denominator are coprime. -/
def Coprime (a b : Nat) : Prop := ∀ d, d ∣ a → d ∣ b → d = 1

/-- Sentence 1: if 2 divides `a ^ 2`, then 2 divides `a`. -/
theorem two_dvd_of_two_dvd_sq (a : Nat) (h : 2 ∣ a ^ 2) : 2 ∣ a := by
  -- >>> GAP g1 (core): `a` leaves remainder 0 or 1 after division by 2; an odd square is odd.
  have : a % 2 = 0 ∨ a % 2 = 1 := by omega
  rcases this with h0 | h1
  · omega
  · obtain ⟨k, hk⟩ := h
    obtain ⟨m, hm⟩ : ∃ m, a = 2 * m + 1 := ⟨a / 2, by omega⟩
    rw [hm] at hk
    grind
  -- <<< GAP g1

/-- Sentence 2: if `a ^ 2 = 2 * b ^ 2` and 2 divides `a`, then 2 divides `b`. -/
theorem two_dvd_right (a b : Nat) (h : a ^ 2 = 2 * b ^ 2) (ha : 2 ∣ a) : 2 ∣ b := by
  -- >>> GAP g2 (core): write `a` as twice a number, then cite sentence 1 for `b`.
  obtain ⟨c, hc⟩ := ha
  rw [hc] at h
  exact two_dvd_of_two_dvd_sq b (by grind)
  -- <<< GAP g2

/-- Sentence 3: coprime numbers are not both even. -/
theorem not_both_even (a b : Nat) (hab : Coprime a b) (ha : 2 ∣ a) (hb : 2 ∣ b) : False := by
  -- >>> GAP g3 (core): 2 would be a common divisor other than 1.
  have h2 := hab 2 ha hb
  omega
  -- <<< GAP g3

/-- The main theorem: no fraction in lowest terms has square 2. -/
theorem no_root_two : ¬ ∃ a b : Nat, Coprime a b ∧ a ^ 2 = 2 * b ^ 2 := by
  intro ⟨a, b, hab, h⟩
  have ha := two_dvd_of_two_dvd_sq a ⟨b ^ 2, h⟩
  exact not_both_even a b hab ha (two_dvd_right a b h ha)

/-- Sentence 1 applied to `a = 6`, so its hypothesis can hold. -/
theorem two_dvd_sq_witness : 2 ∣ 6 :=
  two_dvd_of_two_dvd_sq 6 (by decide)

/-- Sentence 2 applied to `a = b = 0`, the only pair with `a ^ 2 = 2 * b ^ 2`; it is not coprime,
since 2 divides both. -/
theorem two_dvd_right_witness : 2 ∣ 0 :=
  two_dvd_right 0 0 (by decide) (by decide)

end RootTwoSkeleton
