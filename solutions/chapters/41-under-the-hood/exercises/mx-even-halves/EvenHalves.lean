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
  cases x with
  | mk a ha =>
    cases y with
    | mk b hb =>
      change a = b at h
      cases h
      rfl
  -- <<< GAP g1

-- >>> GAP helpers (core): your own lemmas.
-- <<< GAP helpers

/-- Two even quantities with the same half are the same even quantity. -/
theorem half_injective (x y : EvenNat) (h : half x = half y) : x = y := by
  -- >>> GAP g2 (core): two even quantities with the same half are equal.
  apply even_ext
  cases x with
  | mk a ha =>
    cases y with
    | mk b hb =>
      change a / 2 = b / 2 at h
      change a = b
      omega
  -- <<< GAP g2

end EvenHalves
