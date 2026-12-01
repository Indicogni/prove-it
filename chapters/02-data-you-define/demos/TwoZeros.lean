-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoZeros
An integer stored as a sign and a size has two ways to write zero. Lean's own `Int` is an inductive
type with two constructors. Which integer does each constructor build, and can zero be written in
two ways there?
-/
namespace TwoZeros

/-- An integer as a sign flag and a size: `neg` says whether it is below zero. -/
structure SignMag where
  neg : Bool
  mag : Nat

/-- Zero with the sign flag off. -/
def plusZero : SignMag := ⟨false, 0⟩

/-- Zero with the sign flag on: the same number, a different value. -/
def minusZero : SignMag := ⟨true, 0⟩

/-- info: Int.ofNat : Nat → Int -/
#guard_msgs in
#check Int.ofNat

/-- info: Int.negSucc : Nat → Int -/
#guard_msgs in
#check Int.negSucc

/-- info: -1 -/
#guard_msgs in
#eval Int.negSucc 0

/-- info: -5 -/
#guard_msgs in
#eval Int.negSucc 4

/-- info: 0 -/
#guard_msgs in
#eval Int.ofNat 0

example : (-1 : Int) = Int.negSucc 0 := rfl

example : (0 : Int) = Int.ofNat 0 := rfl

#eval Int.negSucc 4 -- @at negSuccFour

end TwoZeros
