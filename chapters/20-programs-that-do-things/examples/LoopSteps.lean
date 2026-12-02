-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LoopSteps
Two loops over response sizes, in bytes, from lesson 20-01. `sumArr` adds them up; `firstOver`
returns the first one above a limit, with an early `return`. The Evaluation Stepper runs both one
pass at a time. What does each loop hand from one pass to the next, and when does it stop?
-/
namespace LoopSteps

/-- The total of the response sizes in `a`. -/
def sumArr (a : Array Nat) : Nat := Id.run do
  let mut s := 0
  for x in a do s := s + x
  return s

/-- The first response size in `xs` that is above `lim`, or `none` when there is none. -/
def firstOver (lim : Nat) (xs : Array Nat) : Option Nat := Id.run do
  for x in xs do
    if x > lim then return some x
  return none

/-- The body of `firstOver lim`'s loop, written out by hand and given a name, so that the
Stepper's frames stay short. Compare it with what `#print firstOver` shows. What does it return
for an element above `lim`, and what for any other? -/
def overBody (lim x : Nat) (_ : Option (Option Nat) × Unit) :
    Id (ForInStep (Option (Option Nat) × Unit)) :=
  if x > lim then pure (ForInStep.done (some (some x), ())) else pure (ForInStep.yield (none, ()))

#eval sumArr #[3, 4, 5] -- @at hook
#eval sumArr #[3, 4] -- @at total
#eval (firstOver 100 #[3, 250, 7, 400]).getD 0 -- @at first
#eval firstOver 100 #[3, 250, 7] -- @at found
#eval firstOver 1000 #[3, 250, 7, 400] -- @at missing
#eval overBody 100 3 (none, ()) -- @at pass1
#eval overBody 100 250 (none, ()) -- @at pass2

end LoopSteps
