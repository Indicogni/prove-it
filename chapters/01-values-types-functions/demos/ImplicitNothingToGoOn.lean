-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ImplicitNothingToGoOn
Lesson 01-04: `always n` is a function that ignores its argument and returns `n`. The type of the
ignored argument is the implicit `α`. In `always 5 "x"` the text fixes `α`. What fixes `α` when
there is no argument at all?
-/
namespace ImplicitNothingToGoOn

/-- The constant function: `always n` takes one more argument, of any type `α`, ignores it, and
returns `n`. -/
def always {α : Type} (n : Nat) : α → Nat := fun _ => n

/-- info: 5 -/
#guard_msgs in
#eval always 5 "x"

/-- info: always 5 : ?m.1 → Nat -/
#guard_msgs in
#check always 5

/--
error: don't know how to synthesize implicit argument `α`
  @always ?m.3 5
context:
⊢ Type
---
error: Failed to infer type of definition `five`
-/
#guard_msgs in
def five := always 5

def fiveForText := always (α := String) 5

/-- info: 5 -/
#guard_msgs in
#eval fiveForText "hello"

end ImplicitNothingToGoOn
