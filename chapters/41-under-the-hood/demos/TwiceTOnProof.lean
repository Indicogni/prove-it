-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwiceTOnProof
Lesson 41-01: `twiceT` is `twice` with its type parameter restricted to `{α : Type}`. Can it take a
proof, with `α` the proposition `2 + 2 = 4`? Lean's answer is pinned below; `α` is given
explicitly so that the message names it. Which of the uses at numbers and at `Prop` still work?
-/
namespace TwiceTOnProof

/-- Apply `f` two times; the type of the argument must live in `Type`. -/
def twiceT {α : Type} (f : α → α) (a : α) : α := f (f a)

/--
error: Application type mismatch: The argument
  2 + 2 = 4
has type
  Prop
of sort `Type` but is expected to have type
  Type
of sort `Type 1` in the application
  @twiceT (2 + 2 = 4)
-/
#guard_msgs in
example := twiceT (α := 2 + 2 = 4) (fun h => h) rfl

/-- info: 5 -/
#guard_msgs in
#eval twiceT (fun n => n + 2) 1

/-- info: twiceT (fun p => ¬p) True : Prop -/
#guard_msgs in
#check twiceT (fun p : Prop => ¬p) True

end TwiceTOnProof
