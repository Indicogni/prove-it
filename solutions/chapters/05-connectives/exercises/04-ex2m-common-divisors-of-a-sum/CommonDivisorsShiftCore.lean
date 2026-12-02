-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CommonDivisorsShiftCore
Core item (math lens) for lesson 05-04: the common divisors of `a` and `b` are exactly the common
divisors of `a` and `a + b`. That is the step behind Euclid's algorithm for the greatest common
divisor. `constructor <;> intro h` is supplied and sets up both directions; each GAP closes one.
The library facts are `Nat.dvd_add` (04-03) and `Nat.dvd_add_right` (05-04).
-/
namespace CommonDivisorsShiftCore

/-- `d` divides `a` and `b` exactly when it divides `a` and `a + b`. -/
theorem common_divisors_shift (d a b : Nat) : d ∣ a ∧ d ∣ b ↔ d ∣ a ∧ d ∣ a + b := by
  constructor <;> intro h
  · -- the direction d ∣ a ∧ d ∣ b → d ∣ a ∧ d ∣ a + b
    -- >>> GAP g1 (core): build the pair from the two halves of h.
    exact ⟨h.1, Nat.dvd_add h.1 h.2⟩
    -- <<< GAP g1
  · -- the direction d ∣ a ∧ d ∣ a + b → d ∣ a ∧ d ∣ b
    -- >>> GAP g2 (core): build the pair; the second half needs one direction of an iff.
    exact ⟨h.1, (Nat.dvd_add_right h.1).mp h.2⟩
    -- <<< GAP g2

end CommonDivisorsShiftCore
