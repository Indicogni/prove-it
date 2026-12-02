-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FullAdder
Warm-up 23-03-ex1. A 64-bit adder in a processor, and in `bv_decide`'s bit-level formula, is a
chain of 64 full adders, one per column. A full adder takes two bits and the carry from the column
to its right, and gives a sum bit and a carry for the column to its left. The sum bit is supplied.
You write the carry, then check the adder's equation on all eight rows. Nothing here models the
chain: one column only.
-/
namespace FullAdder

/-- The sum bit of one column: `true` (1) when an odd number of `a`, `b` and the carry in `c` are
`true`. `^^` is xor on `Bool`. -/
def sumBit (a b c : Bool) : Bool := (a ^^ b) ^^ c

/-- The carry out of one column: `true` (1) when at least two of `a`, `b` and the carry in `c` are
`true`, because then the column's total does not fit in one bit. -/
def carryBit (a b c : Bool) : Bool :=
  -- >>> GAP s1 (warm-up): the carry out of the column, from a, b and the carry in c.
  (a && b) || (b && c) || (a && c)
  -- <<< GAP s1

/-- The full adder's equation: the sum bit plus twice the carry is the number of `true` inputs.
`Bool.toNat` reads `true` as 1 and `false` as 0. How many rows does it cover? -/
theorem full_adder : ∀ a b c : Bool,
    (sumBit a b c).toNat + 2 * (carryBit a b c).toNat = a.toNat + b.toNat + c.toNat := by
  -- >>> GAP g1 (warm-up): eight rows, each a closed claim about Bool values.
  decide
  -- <<< GAP g1

end FullAdder
