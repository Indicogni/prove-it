-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CastArrow
Lessons 01-02 and 01-00: a natural number inside an expression whose type is `Int`. Where does
the subtraction happen, on `Nat` or on `Int`? `#check` shows the expression as Lean read it. Then
two refunds that look alike: do they agree when the fee is bigger than the payment?
-/
namespace CastArrow

/-- info: ↑5 - 7 : Int -/
#guard_msgs in
#check ((5 : Nat) - 7 : Int)

/-- info: -2 -/
#guard_msgs in
#eval ((5 : Nat) - 7 : Int)

/-- The refund written directly: the result is an `Int`. -/
def refundDirect (paid fee : Nat) : Int := paid - fee

/-- The difference of two natural numbers, as a natural number. -/
def diff (paid fee : Nat) : Nat := paid - fee

/-- The same refund, with the difference first given a name. -/
def refundNamed (paid fee : Nat) : Int := diff paid fee

/-- info: -20 -/
#guard_msgs in
#eval refundDirect 30 50

/-- info: 0 -/
#guard_msgs in
#eval refundNamed 30 50

/-- The direct refund with the cast written by hand: an ascription, not `↑`. -/
def refundCast (paid fee : Nat) : Int := (paid : Int) - fee

/-- info: -20 -/
#guard_msgs in
#eval refundCast 30 50

#eval ((5 : Nat) - 7 : Int) -- @at castSub
#eval refundDirect 30 50 -- @at refundDirect
#eval refundNamed 30 50 -- @at refundNamed
#eval refundCast 30 50 -- @at refundCast

end CastArrow
