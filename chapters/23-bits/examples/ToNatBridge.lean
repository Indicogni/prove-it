-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ToNatBridge
Lesson 23-01. A payments service adds two `UInt64` amounts. Read back with `.toNat`, is the sum
of the words the sum of the two natural numbers? Evaluate both sides at the top of the range,
then step through the proof: what is the goal after the rewrite, and which hypothesis does
`omega` need? Nothing here says which amounts a real caller passes.
-/
namespace ToNatBridge

#eval ((0xFFFF_FFFF_FFFF_FFFF : UInt64) + 2).toNat -- @at wrapped

#eval (0xFFFF_FFFF_FFFF_FFFF : UInt64).toNat + (2 : UInt64).toNat -- @at unwrapped

/-- When the two amounts, as natural numbers, add up to less than `2 ^ 64`, the `UInt64` sum
read back with `.toNat` is the sum of the natural numbers. What does the rewrite put into the
goal, and what does `omega` do with `h`? -/
theorem toNat_add_of_lt (a b : UInt64) (h : a.toNat + b.toNat < 2 ^ 64) :
    (a + b).toNat = a.toNat + b.toNat := by
  rw [UInt64.toNat_add] -- @at s1
  omega -- @at s2

end ToNatBridge
