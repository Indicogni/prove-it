-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EuclidSpec
Stretch 09-01-ex3. Euclid's algorithm replaces the pair `(a, b)` by `(b, a % b)` until the second
number is `0`. The lines `termination_by` and `decreasing_by` tell Lean why the recursion stops;
lesson 09-03 explains them, and you do not need them here. Prove that whatever `euclid` returns
meets the divisibility spec `IsGcd`, for every pair.
-/
namespace EuclidSpec

/-- The remainder is smaller than the divisor, when the divisor is not 0. -/
theorem rem_lt (a b : Nat) (h : ¬b = 0) : a % b < b :=
  Nat.mod_lt a (by omega)

/-- Euclid's algorithm: replace `(a, b)` by `(b, a % b)` until `b` is `0`. -/
def euclid (a b : Nat) : Nat :=
  if b = 0 then a else euclid b (a % b)
termination_by b
decreasing_by exact rem_lt a b (by assumption)

/-- `d` is a common divisor of `a` and `b`, and every common divisor `e` divides `d`. -/
def IsGcd (d a b : Nat) : Prop := d ∣ a ∧ d ∣ b ∧ ∀ e, e ∣ a → e ∣ b → e ∣ d

#guard euclid 1071 462 == 21

-- >>> GAP g1 (stretch): prove that Euclid's answer meets the spec, for every pair.
theorem euclid_isGcd (a b : Nat) : IsGcd (euclid a b) a b := by
  fun_induction euclid a b with
  | case1 a =>
    refine ⟨Nat.dvd_refl a, Nat.dvd_zero a, ?_⟩
    intro e ha _
    exact ha
  | case2 a b h ih =>
    obtain ⟨h1, h2, h3⟩ := ih
    refine ⟨(Nat.dvd_mod_iff h1).mp h2, h1, ?_⟩
    intro e ha hb
    exact h3 e hb ((Nat.dvd_mod_iff hb).mpr ha)
-- <<< GAP g1

end EuclidSpec
