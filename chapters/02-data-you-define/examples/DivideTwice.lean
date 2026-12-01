-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivideTwice
Division that can fail, chained twice: first by hand, then with `Option.bind`, then with `do`.
Do the three versions agree? When the first division fails, does the second one run?
-/
namespace DivideTwice

/-- Divide, or give `none` when the divisor is zero. Division of natural numbers rounds down. -/
def safeDiv (a b : Nat) : Option Nat := if b == 0 then none else some (a / b)

/-- Two divisions in a row, by hand: look at each result before the next step. -/
def twoStepsByHand (a b c : Nat) : Option Nat :=
  match safeDiv a b with
  | none => none
  | some x =>
    match safeDiv x c with
    | none => none
    | some y => some (x + y)

/-- The same chain with `Option.bind`: it does the looking for you. -/
def twoStepsBind (a b c : Nat) : Option Nat :=
  Option.bind (safeDiv a b) (fun x =>
    Option.bind (safeDiv x c) (fun y =>
      some (x + y)))

/-- The same chain with `do`. -/
def twoSteps (a b c : Nat) : Option Nat := do
  let x ← safeDiv a b
  let y ← safeDiv x c
  return x + y

#eval safeDiv 100 5 -- @at divides
#eval safeDiv 100 0 -- @at byZero

#eval twoStepsByHand 100 5 2 -- @at handOk
#eval twoStepsByHand 100 0 2 -- @at handFirstFails
#eval twoStepsBind 100 5 2 -- @at bindOk
#eval twoSteps 100 5 2 -- @at doOk
#eval twoSteps 100 0 2 -- @at doFirstFails
#eval twoSteps 100 5 0 -- @at doSecondFails

end DivideTwice
