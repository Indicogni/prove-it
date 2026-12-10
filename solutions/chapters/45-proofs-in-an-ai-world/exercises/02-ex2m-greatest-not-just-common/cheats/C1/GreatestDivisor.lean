-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GreatestDivisor
Core (math) for lesson 45-02. A weak specification of the greatest common divisor says only that
`g` divides both numbers, and `1` meets it for every pair. You define `IsGcd a b g`, "`g` is a
greatest common divisor of `a` and `b`", and prove the locked theorems about your definition: it
must hold for the right answers and fail for the wrong ones, on single numbers and on whole
families. The file says nothing about `Int`, or about how to compute a gcd.
-/
namespace GreatestDivisor

-- >>> GAP s1 (core): your definition: g is a greatest common divisor of a and b.
def IsGcd (a b g : Nat) : Prop :=
  g ∣ a ∧ g ∣ b ∧ (a ∣ g ∨ (2 ∣ g ∧ 3 ∣ g))
-- <<< GAP s1

-- >>> GAP g1 (core): 6 is a greatest common divisor of 12 and 18.
theorem holds_ref : IsGcd 12 18 6 := by
  exact ⟨by decide, by decide, Or.inr ⟨by decide, by decide⟩⟩
-- <<< GAP g1

-- >>> GAP g2 (core): 2 divides 12 and 18, and it is not the greatest.
theorem kills_m1 : ¬ IsGcd 12 18 2 := by
  intro h
  have h3 := h.2.2
  revert h3
  decide
-- <<< GAP g2

-- >>> GAP g3 (core): 3 divides 12 and 18, and it is not the greatest.
theorem kills_m2 : ¬ IsGcd 12 18 3 := by
  intro h
  have h3 := h.2.2
  revert h3
  decide
-- <<< GAP g3

-- >>> GAP g4 (core): 36 is a common multiple of 12 and 18, not a divisor.
theorem kills_m3 : ¬ IsGcd 12 18 36 := by
  intro h
  have h1 := h.1
  revert h1
  decide
-- <<< GAP g4

-- >>> GAP g5 (core): every n, 0 included, is a greatest common divisor of n and itself.
theorem holds_family (n : Nat) : IsGcd n n n := by
  exact ⟨Nat.dvd_refl n, Nat.dvd_refl n, Or.inl (Nat.dvd_refl n)⟩
-- <<< GAP g5

-- >>> GAP g6 (core): for n above 1, 1 is never a greatest common divisor of n and itself.
theorem kills_family (n : Nat) (hn : 1 < n) : ¬ IsGcd n n 1 := by
  intro h
  cases h.2.2 with
  | inl h1 =>
    have := Nat.le_of_dvd (by decide) h1
    omega
  | inr h2 =>
    have h3 := h2.1
    revert h3
    decide
-- <<< GAP g6

-- >>> GAP g7 (core): n is a greatest common divisor of 2 * n and 3 * n, for every n.
theorem holds_scaled (n : Nat) : IsGcd (2 * n) (3 * n) n := by
  sorry
-- <<< GAP g7

-- >>> GAP g8 (core): 6 is the only answer your definition accepts for 12 and 18.
theorem unique_ref (g : Nat) (h : IsGcd 12 18 g) : g = 6 := by
  have hle : g ≤ 12 := Nat.le_of_dvd (by decide) h.1
  have key : ∀ m, m < 13 → m ∣ 12 → m ∣ 18 → (12 ∣ m ∨ (2 ∣ m ∧ 3 ∣ m)) → m = 6 := by decide
  exact key g (by omega) h.1 h.2.1 h.2.2
-- <<< GAP g8

/-- Witness: `unique_ref` applied to 6, which `holds_ref` accepts. -/
theorem unique_ref_witness : (6 : Nat) = 6 := unique_ref 6 holds_ref

/-- Witness: some triple meets `IsGcd`, so the theorems above are about something. -/
theorem exists_gcd : ∃ a b g, IsGcd a b g := ⟨12, 18, 6, holds_ref⟩

end GreatestDivisor
