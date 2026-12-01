-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorShadow
Core item for lesson 06-02, math lens. A teammate meant "every multiple of `a` is a multiple of 3,
when 3 divides `a`" and wrote `∀ a : Nat, a ∣ b → 3 ∣ b` under a parameter that was also called
`a`. Refute what the inner statement says at `b = 1`, then prove what was meant.
-/
namespace DivisorShadow

/-- The teammate's inner statement at `b = 1`, read on its own: every divisor of 1 makes 3 divide
1. It is false. -/
theorem inner_claim_false_at_one : ¬ ∀ a : Nat, a ∣ 1 → 3 ∣ 1 := by
  intro hall
  -- >>> GAP g1 (core): reach False from hall.
  exact absurd (hall 1 (Nat.dvd_refl 1)) (by decide)
  -- <<< GAP g1

/-- What the teammate meant: if 3 divides `a`, then 3 divides every multiple `b` of `a`. -/
theorem multiples_renamed (a : Nat) (h : 3 ∣ a) : ∀ b : Nat, a ∣ b → 3 ∣ b := by
  -- >>> GAP g2 (core): introduce b and its hypothesis, then chain the two divisibilities.
  intro b hb
  exact Nat.dvd_trans h hb
  -- <<< GAP g2

/-- Witness: `multiples_renamed` at `a = 6`, with one `decide` for its hypothesis. -/
theorem multiples_renamed_witness : ∀ b : Nat, 6 ∣ b → 3 ∣ b :=
  multiples_renamed 6 (by decide)

end DivisorShadow
