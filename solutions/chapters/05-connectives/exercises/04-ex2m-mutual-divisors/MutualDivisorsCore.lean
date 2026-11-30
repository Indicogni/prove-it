-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MutualDivisorsCore
Core item (math lens) for lesson 05-04: two natural numbers that divide each other have the same
divisors. `constructor <;> intro h` is supplied and sets up both directions; each GAP closes one.
The only library fact needed is `Nat.dvd_trans` (04-04).
-/
namespace MutualDivisorsCore

/-- If `a` and `b` divide each other, then `c` divides `a` exactly when `c` divides `b`. -/
theorem dvd_left_iff_of_mutual (a b c : Nat) (hab : a ∣ b) (hba : b ∣ a) : c ∣ a ↔ c ∣ b := by
  constructor <;> intro h
  · -- the direction c ∣ a → c ∣ b
    -- >>> GAP g1 (core): from c ∣ a and a ∣ b, chain the two divisibilities.
    exact Nat.dvd_trans h hab
    -- <<< GAP g1
  · -- the direction c ∣ b → c ∣ a
    -- >>> GAP g2 (core): from c ∣ b and b ∣ a, chain the two divisibilities.
    exact Nat.dvd_trans h hba
    -- <<< GAP g2

/-- Witness: `dvd_left_iff_of_mutual` at `a := 3`, `b := 3`, `c := 2`; one `decide` per
hypothesis. -/
theorem mutual_witness : 2 ∣ 3 ↔ 2 ∣ 3 :=
  dvd_left_iff_of_mutual 3 3 2 (by decide) (by decide)

end MutualDivisorsCore
