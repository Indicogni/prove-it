-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideTheCheck
Lesson 21-01 (M48, revisited from 10-02). Three functions ask whether a log line holds the field
`"ERROR"`. The first asks whether some index anywhere holds it; the second asks whether the
array contains it; the third asks about the indices below the size only. A program can branch
only on a question it can answer while it runs. Which of the three does Lean accept?
-/
namespace DecideTheCheck

/--
error: failed to synthesize instance of type class
  Decidable (∃ i, fields[i]? = some "ERROR")

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
def hasErrorAnywhere (fields : Array String) : Bool :=
  if h : ∃ i : Nat, fields[i]? = some "ERROR" then true else false

def hasError (fields : Array String) : Bool :=
  if "ERROR" ∈ fields then true else false

def hasErrorBefore (fields : Array String) : Bool :=
  if ∃ i < fields.size, fields[i]? = some "ERROR" then true else false

/-- info: true -/
#guard_msgs in
#eval hasError #["GET", "/pay", "ERROR"]

/-- info: true -/
#guard_msgs in
#eval hasErrorBefore #["GET", "/pay", "ERROR"]

end DecideTheCheck
