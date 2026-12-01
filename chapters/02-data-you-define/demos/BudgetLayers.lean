-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# BudgetLayers
A step budget that can run out, built two ways: a state over failure (`StateT Nat (Except String)`)
and failure over a state (`ExceptT String (StateM Nat)`). Each type unfolds to a plain function
type. When the fourth step fails, which of the two still reports the count?
Read-only: `ExceptT` is not part of the course's schedule; it appears here only for the contrast.
-/
namespace BudgetLayers

-- A state over failure: a function from the count to either an error, or a (result, count) pair.
example : StateT Nat (Except String) Unit = (Nat → Except String (Unit × Nat)) := rfl

-- Failure over a state: a function from the count to a pair (either an error or a result, count).
example : ExceptT String (StateM Nat) Unit = (Nat → Except String Unit × Nat) := rfl

/-- One step that may fail: at most three steps are allowed. -/
def step : StateT Nat (Except String) Unit := do
  let n ← get
  if n ≥ 3 then throw "budget exhausted"
  set (n + 1)

/-- Four steps. -/
def four : StateT Nat (Except String) Unit := do
  step
  step
  step
  step

/-- The same step with the layers the other way round. -/
def stepKeepCount : ExceptT String (StateM Nat) Unit := do
  let n ← get
  if n ≥ 3 then throw "budget exhausted"
  set (n + 1)

/-- Four steps, layers the other way round. -/
def fourKeepCount : ExceptT String (StateM Nat) Unit := do
  stepKeepCount
  stepKeepCount
  stepKeepCount
  stepKeepCount

/-- info: Except.error "budget exhausted" -/
#guard_msgs in
#eval four.run 0

/-- info: (Except.error "budget exhausted", 3) -/
#guard_msgs in
#eval fourKeepCount.run.run 0

end BudgetLayers
