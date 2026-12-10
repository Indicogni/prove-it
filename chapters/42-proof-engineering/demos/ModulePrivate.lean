-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
module
/-!
# ModulePrivate
Lesson 42-03: a file that starts with `module` takes part in Lean's module system. Two definitions,
one written plainly and one marked `public`. What does `#print` say about each?
-/
namespace ModulePrivate

/-- A helper the file uses internally. -/
def step (n : Nat) : Nat := n + 1

/-- The definition the file offers to other files. -/
public def twoSteps (n : Nat) : Nat := step (step n)

/--
info: private def ModulePrivate.step : Nat → Nat :=
fun n => n + 1
-/
#guard_msgs in
#print step

/--
info: def ModulePrivate.twoSteps : Nat → Nat :=
fun n => step (step n)
-/
#guard_msgs in
#print twoSteps

end ModulePrivate
