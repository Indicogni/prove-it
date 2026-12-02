-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ZModIsARing
`ZMod n` has an addition and a multiplication. Do they follow the usual laws, so that `ring` works
inside `ZMod 4`? How many elements does `ZMod 4` have? And what is `2 * 2` there?
-/
namespace ZModIsARing

/-- info: ZMod.commRing (n : ℕ) : CommRing (ZMod n) -/
#guard_msgs in
#check ZMod.commRing

/-- The square of a sum, in `ZMod 4`. -/
example (x y : ZMod 4) : (x + y) ^ 2 = x ^ 2 + 2 * x * y + y ^ 2 := by
  ring

/-- info: ZMod.card (n : ℕ) [Fintype (ZMod n)] : Fintype.card (ZMod n) = n -/
#guard_msgs in
#check ZMod.card

#eval (2 : ZMod 4) * 2 -- @at twoTimesTwo

/-- info: Int.quotientSpanNatEquivZMod (n : ℕ) : ℤ ⧸ Ideal.span {↑n} ≃+* ZMod n -/
#guard_msgs in
#check Int.quotientSpanNatEquivZMod

end ZModIsARing
