-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StateCounter
A counter with no variable that changes: each step takes the current count and returns the next
one. What does `run` hand back? And with a budget that can run out, where does the chain stop?
-/
namespace StateCounter

-- `Unit` is the type with one value, `()`: the result of a step that has nothing to report.
/-- info: () : Unit -/
#guard_msgs in
#check ()

/-- By hand: a step is a function from the count before to a pair, (result, count after). -/
def tickByHand (n : Nat) : Unit × Nat := ((), n + 1)

/-- Three steps by hand: each step's count goes into the next step. -/
def countThreeByHand (n0 : Nat) : Nat × Nat :=
  let (_, n1) := tickByHand n0
  let (_, n2) := tickByHand n1
  let (_, n3) := tickByHand n2
  (n3, n3)

/-- info: (3, 3) -/
#guard_msgs in
#eval countThreeByHand 0

/-- One step: add one to the count. -/
def tick : StateM Nat Unit := modify (fun n => n + 1)

/-- Three steps, then read the count. -/
def countThree : StateM Nat Nat := do
  tick
  tick
  tick
  let n ← get
  return n

/-- info: (3, 3) -/
#guard_msgs in
#eval countThree.run 0

/-- info: (13, 13) -/
#guard_msgs in
#eval countThree.run 10

-- Each step of `countThree`, run on its own from the count it receives: (result, count after).
#eval tick.run 0 -- @at tick0
#eval tick.run 1 -- @at tick1
#eval tick.run 2 -- @at tick2
#eval (get : StateM Nat Nat).run 3 -- @at get3
#eval (pure 3 : StateM Nat Nat).run 3 -- @at return3
#eval countThree.run 0 -- @at countThree0

/-- One step that may fail: at most three steps are allowed. -/
def step : StateT Nat (Except String) Unit := do
  let n ← get
  if n ≥ 3 then throw "budget exhausted"
  set (n + 1)

/-- Three steps. -/
def three : StateT Nat (Except String) Unit := do
  step
  step
  step

/-- Four steps. -/
def four : StateT Nat (Except String) Unit := do
  step
  step
  step
  step

/-- info: Except.ok ((), 3) -/
#guard_msgs in
#eval three.run 0

/-- info: Except.error "budget exhausted" -/
#guard_msgs in
#eval four.run 0

end StateCounter
