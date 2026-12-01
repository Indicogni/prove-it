-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SquareOfSum
The square of a sum, `(a + b) * (a + b) = a * a + 2 * (a * b) + b * b`, over `Nat`, proved by a
`calc` chain: four links, each with its own reason. The first three links multiply out and
reorder products with library equations; the last link is linear and `omega` closes it. Every
step carries its SAFE or CHOICE label for Proof Theater (lesson 07-05). It says nothing about
`Int`, about real numbers, or about fixed-width machine integers.
-/
namespace SquareOfSum

/-- The square of a sum, multiplied out one link at a time. Which reason does each link need? -/
theorem square_of_sum (a b : Nat) :
    (a + b) * (a + b) = a * a + 2 * (a * b) + b * b := by
  calc (a + b) * (a + b) -- @at q0 -- @choice
      = a * (a + b) + b * (a + b) := by
        rw [Nat.add_mul] -- @at q1 -- @safe
    _ = (a * a + a * b) + (b * a + b * b) := by
        rw [Nat.mul_add, Nat.mul_add] -- @at q2 -- @safe
    _ = (a * a + a * b) + (a * b + b * b) := by
        rw [Nat.mul_comm b a] -- @at q3 -- @safe
    _ = a * a + 2 * (a * b) + b * b := by
        omega -- @at q4 -- @safe

end SquareOfSum
