-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BinaryCounter
Lesson 25-01, the math half of the pair: a natural number written as a list of bits, least
significant bit first, and the increment that works on the bits. `val` is the abstraction function
from bit lists to numbers. Does adding one on the bits, then reading the number, give the same as
reading the number, then adding one? The file says nothing about fixed-width counters or overflow.
-/
namespace BinaryCounter

/-- The number a list of bits stands for, least significant bit first: `[true, false, true]` is 5.
A 0 bit in front doubles the rest; a 1 bit doubles it and adds one. -/
def val : List Bool → Nat
  | [] => 0
  | false :: bs => 2 * val bs
  | true :: bs => 2 * val bs + 1

/-- Add one on the bits: a 0 bit becomes 1 and the carry stops; a 1 bit becomes 0 and carries. -/
def inc : List Bool → List Bool
  | [] => [true]
  | false :: bs => true :: bs
  | true :: bs => false :: inc bs

#eval val [true, true, false, true] -- @at v11
#eval inc [true, true, false, true] -- @at inc11
#eval val (inc [true, true, false, true]) -- @at v12

-- Two more lists, two more numbers, the same agreement.
#guard val (inc [true, true, true]) == val [true, true, true] + 1
#guard val (inc []) == val [] + 1

-- Different lists, the same number: a 0 bit at the end adds nothing.
#guard [true] ≠ [true, false]
#guard val [true] == val [true, false]

/-- Increment on the bits, then read the number; or read the number, then add one. -/
theorem val_inc (bs : List Bool) : val (inc bs) = val bs + 1 := by
  induction bs with -- @at c1
  | nil => rfl -- @at c0
  | cons b bs ih =>
    cases b with -- @at c2
    | false =>
      simp only [inc, val] -- @at c3
    | true =>
      simp only [inc, val, ih] -- @at c4
      omega -- @at c5

end BinaryCounter
