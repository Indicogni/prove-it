-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# NatInsideInt
Lesson 01-02 `:::deeper` and the chapter review: two definitions of a refund, both returning an
`Int`, both taking `Nat` arguments. The second names the difference before returning it. Do they
agree when the fee is bigger than the payment? Read-only: `let` is taught in lesson 02-06.
-/
namespace NatInsideInt

/-- The difference written directly. -/
def refundDirect (paid fee : Nat) : Int := paid - fee

/-- The same difference, first given a name. -/
def refundNamed (paid fee : Nat) : Int :=
  let diff := paid - fee
  diff

/-- info: -20 -/
#guard_msgs in
#eval refundDirect 30 50

/-- info: 0 -/
#guard_msgs in
#eval refundNamed 30 50

end NatInsideInt
