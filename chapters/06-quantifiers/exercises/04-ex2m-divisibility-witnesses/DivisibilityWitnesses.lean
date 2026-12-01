-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisibilityWitnesses
Core 06-04-ex2m (math variant). On `Nat`, `a ∣ b` means "there is a `c` with `b = a * c`", so a
proof of a divisibility is a witness and an equation. The first statement hands you the equation;
the second asks for a number with four properties at once. Core `Nat` divisibility only.
-/
namespace DivisibilityWitnesses

-- >>> GAP g1 (core): prove that `a` divides `b`, using the equation `h`.
theorem dvd_of_eq_mul (a b k : Nat) (h : b = a * k) : a ∣ b := by
  sorry -- GAP
-- <<< GAP g1

-- >>> GAP g2 (core): prove that 4 and 6 have a common multiple strictly between 0 and 24.
theorem common_multiple_4_6 : ∃ c, 0 < c ∧ 4 ∣ c ∧ 6 ∣ c ∧ c < 24 := by
  sorry -- GAP
-- <<< GAP g2

/-- Witness: `dvd_of_eq_mul` at `a := 5`, `b := 35`, `k := 7`; `rfl` proves the hypothesis
`35 = 5 * 7`. -/
theorem dvd_of_eq_mul_witness : 5 ∣ 35 :=
  dvd_of_eq_mul 5 35 7 (by rfl)

end DivisibilityWitnesses
