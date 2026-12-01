-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GcdSpec
Two ways to say what the greatest common divisor of `a` and `b` is. `GreatestDiv` reads
"greatest" with `≤`; `IsGcd` reads it with `∣`, divides. Does each of them name an answer for
every pair, including `0` and `0`? And does core's `Nat.gcd` meet `IsGcd`?
-/
namespace GcdSpec

/-- `d` is a common divisor of `a` and `b`, and every common divisor `e` divides `d`. -/
def IsGcd (d a b : Nat) : Prop := d ∣ a ∧ d ∣ b ∧ ∀ e, e ∣ a → e ∣ b → e ∣ d

/-- `d` is a common divisor of `a` and `b`, and every common divisor `e` is at most `d`. -/
def GreatestDiv (d a b : Nat) : Prop := d ∣ a ∧ d ∣ b ∧ ∀ e, e ∣ a → e ∣ b → e ≤ d

/-- Core's `Nat.gcd` meets the divisibility spec, for every pair. -/
theorem gcd_isGcd (a b : Nat) : IsGcd (Nat.gcd a b) a b :=
  ⟨Nat.gcd_dvd_left a b, Nat.gcd_dvd_right a b, fun _ ha hb => Nat.dvd_gcd ha hb⟩

/-- At `0` and `0`, is there a greatest common divisor in the `≤` sense? -/
theorem no_greatest_zero : ¬ ∃ d, GreatestDiv d 0 0 := by
  intro h -- @at z1
  obtain ⟨d, _, _, hle⟩ := h -- @at z2
  have hbig := hle (d + 1) (Nat.dvd_zero (d + 1)) (Nat.dvd_zero (d + 1)) -- @at z3
  omega -- @at z4

/-- The divisibility spec has an answer at `0` and `0`: which number? -/
theorem zero_isGcd_zero : IsGcd 0 0 0 := by
  refine ⟨Nat.dvd_zero 0, Nat.dvd_zero 0, ?_⟩
  intro e _ _
  exact Nat.dvd_zero e

end GcdSpec
