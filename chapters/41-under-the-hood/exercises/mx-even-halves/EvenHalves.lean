-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvenHalves
A packing tool splits even quantities into two equal halves. An even quantity is a number together
with a proof that it is even. Two of them are compared by their numbers. Nothing here models odd
quantities or rounding.
-/
namespace EvenHalves

/-- A natural number together with a proof that it is even. -/
def EvenNat : Type := {n : Nat // n % 2 = 0}

/-- Half of an even quantity. -/
def half (x : EvenNat) : Nat := x.val / 2

/-- Two even quantities with the same number are the same even quantity. -/
theorem even_ext (x y : EvenNat) (h : x.val = y.val) : x = y := by
  -- >>> GAP g1 (core): two even quantities with the same number are equal.
  sorry -- GAP
  -- <<< GAP g1

-- >>> GAP helpers (core): your own lemmas.
-- <<< GAP helpers

/-- Two even quantities with the same half are the same even quantity. -/
theorem half_injective (x y : EvenNat) (h : half x = half y) : x = y := by
  -- >>> GAP g2 (core): two even quantities with the same half are equal.
  sorry -- GAP
  -- <<< GAP g2

end EvenHalves
