-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorShadow
Core item for lesson 06-02, math lens. A teammate meant "every divisor of `a` is positive, when `a`
is positive" and wrote `∀ a : Nat, a ∣ a → 0 < a` under a parameter that was also called `a`.
Refute what the inner statement says, at 0, then prove what was meant.
-/
namespace DivisorShadow

/-- The teammate's inner statement, read on its own: every number that divides itself is
positive. Every number divides itself, and 0 is not positive, so it is false. -/
theorem inner_claim_false_at_zero : ¬ ∀ a : Nat, a ∣ a → 0 < a := by
  intro hall
  -- >>> GAP g1 (core): reach False from hall.
  exact absurd (hall 0 (Nat.dvd_refl 0)) (by decide)
  -- <<< GAP g1

/-- What the teammate meant: if `a` is positive, then every divisor `d` of `a` is positive. -/
theorem divisors_renamed (a : Nat) (h : 0 < a) : ∀ d : Nat, d ∣ a → 0 < d := by
  -- >>> GAP g2 (core): introduce d and its hypothesis, then use the library fact for positivity.
  intro d hd
  exact Nat.pos_of_dvd_of_pos hd h
  -- <<< GAP g2

/-- Witness: `divisors_renamed` at `a = 6`, with one `decide` for its hypothesis. -/
theorem divisors_renamed_witness : ∀ d : Nat, d ∣ 6 → 0 < d :=
  divisors_renamed 6 (by decide)

end DivisorShadow
