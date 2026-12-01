-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideBridge
Lesson 03-01. `decide` takes a statement and returns a `Bool`, but only for a statement that
comes with a decision procedure. What is the type of `decide`, and what does `#eval` print when
you hand it a statement instead of a `Bool`?
-/
namespace DecideBridge

/-- info: decide : (p : Prop) → [self : Decidable p] → Bool -/
#guard_msgs in
#check @decide

/-- info: Decidable (p : Prop) : Type -/
#guard_msgs in
#check Decidable

/-- info: decide (2 + 2 = 4) : Bool -/
#guard_msgs in
#check decide (2 + 2 = 4)

/-- info: true -/
#guard_msgs in
#eval decide (2 + 2 = 4)

/-- info: false -/
#guard_msgs in
#eval decide (2 + 2 = 5)

/-- info: false -/
#guard_msgs in
#eval (2 + 2 = 5 : Prop)

end DecideBridge
