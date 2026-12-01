-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MultiplesByRewriting
Core item for lesson 07-02, math lens: two facts about multiples, each proved by rewriting.
`a ∣ b` (read "a divides b") means `b = a * c` for some `c`. Core `Nat` only.
-/
namespace MultiplesByRewriting

/-- Every number divides each of its multiples, whichever side the factor is written on. -/
theorem dvd_mul_left (a b : Nat) : a ∣ b * a := by
  -- >>> GAP g1 (core): name the witness, then make the two products match.
  exists b
  rw [Nat.mul_comm]
  -- <<< GAP g1

/-- A multiple of `d`, scaled by `c`, is still a multiple of `d`. -/
theorem scaled_multiple (a c d k : Nat) (hk : a = d * k) : c * a = d * (k * c) := by
  -- >>> GAP g2 (core): replace a, then reorder and regroup the product.
  rw [hk, Nat.mul_comm c, Nat.mul_assoc]
  -- <<< GAP g2

/-- Witness: `scaled_multiple` at `a := 6`, `c := 3`, `d := 2`, `k := 3`; one `decide` for the
hypothesis. -/
theorem scaled_multiple_witness : 3 * 6 = 2 * (3 * 3) :=
  scaled_multiple 6 3 2 3 (by decide)

end MultiplesByRewriting
