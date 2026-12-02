-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HalfAdder
Lesson 23-03. The rightmost column of a binary addition has no carry coming in: two bits in, a sum
bit and a carry out. That circuit is a half adder. Predict each value first: what is 1 + 1 in
binary, as a sum bit and a carry? Then read the claim that checks the circuit on every row. Only
one column here; a column with a carry coming in is the Warm-up.
-/
namespace HalfAdder

/-- The sum bit of a column with no carry in: `true` (1) when exactly one input is `true`.
`^^` is xor on `Bool`. -/
def halfSum (a b : Bool) : Bool := a ^^ b

/-- The carry out of that column: `true` (1) when both inputs are `true`. -/
def halfCarry (a b : Bool) : Bool := a && b

-- 0 + 0 and 0 + 1: the pair (sum, carry) for each.
#eval (halfSum false false, halfCarry false false) -- @at zeroZero
#eval (halfSum false true, halfCarry false true) -- @at zeroOne

-- 1 + 0: which bit is 1, the sum or the carry?
#eval (halfSum true false, halfCarry true false) -- @at oneZero

-- 1 + 1: the column's total is 2. How is 2 written in one column plus a carry?
#eval (halfSum true true, halfCarry true true) -- @at oneOne

-- Each row read as a number: the sum bit plus twice the carry.
#eval (halfSum false false).toNat + 2 * (halfCarry false false).toNat -- @at valueZeroZero
#eval (halfSum false true).toNat + 2 * (halfCarry false true).toNat -- @at valueZeroOne
#eval (halfSum true false).toNat + 2 * (halfCarry true false).toNat -- @at valueOneZero
#eval (halfSum true true).toNat + 2 * (halfCarry true true).toNat -- @at valueOneOne

/-- The half adder's equation: the sum bit plus twice the carry is the number of `true` inputs.
`Bool.toNat` reads `true` as 1 and `false` as 0. -/
theorem half_adder : ∀ a b : Bool,
    (halfSum a b).toNat + 2 * (halfCarry a b).toNat = a.toNat + b.toNat := by
  decide -- @at s1

end HalfAdder
