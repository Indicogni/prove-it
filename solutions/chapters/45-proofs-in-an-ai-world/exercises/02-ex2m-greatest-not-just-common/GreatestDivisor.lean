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
  g ∣ a ∧ g ∣ b ∧ ∀ d, d ∣ a → d ∣ b → d ∣ g
-- <<< GAP s1

-- >>> GAP g1 (core): 6 is a greatest common divisor of 12 and 18.
theorem holds_ref : IsGcd 12 18 6 := by
  refine ⟨by decide, by decide, ?_⟩
  intro d ha hb
  exact (Nat.dvd_add_right ha).mp hb
-- <<< GAP g1

-- >>> GAP g2 (core): 2 divides 12 and 18, and it is not the greatest.
theorem kills_m1 : ¬ IsGcd 12 18 2 := by
  intro h
  have h6 := h.2.2 6 (by decide) (by decide)
  revert h6
  decide
-- <<< GAP g2

-- >>> GAP g3 (core): 3 divides 12 and 18, and it is not the greatest.
theorem kills_m2 : ¬ IsGcd 12 18 3 := by
  intro h
  have h6 := h.2.2 6 (by decide) (by decide)
  revert h6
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
  refine ⟨Nat.dvd_refl n, Nat.dvd_refl n, ?_⟩
  intro d ha _
  exact ha
-- <<< GAP g5

-- >>> GAP g6 (core): for n above 1, 1 is never a greatest common divisor of n and itself.
theorem kills_family (n : Nat) (hn : 1 < n) : ¬ IsGcd n n 1 := by
  intro h
  have h1 := h.2.2 n (Nat.dvd_refl n) (Nat.dvd_refl n)
  have := Nat.le_of_dvd (by decide) h1
  omega
-- <<< GAP g6

-- >>> GAP g7 (core): n is a greatest common divisor of 2 * n and 3 * n, for every n.
theorem holds_scaled (n : Nat) : IsGcd (2 * n) (3 * n) n := by
  refine ⟨⟨2, by omega⟩, ⟨3, by omega⟩, ?_⟩
  intro d h2 h3
  have h3' : d ∣ 2 * n + n := by
    have h : 3 * n = 2 * n + n := by omega
    rw [h] at h3
    exact h3
  exact (Nat.dvd_add_right h2).mp h3'
-- <<< GAP g7

-- >>> GAP g8 (core): 6 is the only answer your definition accepts for 12 and 18.
theorem unique_ref (g : Nat) (h : IsGcd 12 18 g) : g = 6 := by
  have h6 := h.2.2 6 (by decide) (by decide)
  have hle : g ≤ 12 := Nat.le_of_dvd (by decide) h.1
  have key : ∀ m, m < 13 → m ∣ 12 → m ∣ 18 → 6 ∣ m → m = 6 := by decide
  exact key g (by omega) h.1 h.2.1 h6
-- <<< GAP g8

/-- Witness: `unique_ref` applied to 6, which `holds_ref` accepts. -/
theorem unique_ref_witness : (6 : Nat) = 6 := unique_ref 6 holds_ref

/-- Witness: some triple meets `IsGcd`, so the theorems above are about something. -/
theorem exists_gcd : ∃ a b g, IsGcd a b g := ⟨12, 18, 6, holds_ref⟩

end GreatestDivisor
