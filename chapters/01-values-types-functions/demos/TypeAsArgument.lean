-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TypeAsArgument
Lesson 01-04: the `twice` of lesson 01-03 works on `Nat` only. What does Lean say when you hand
it a function on text? Then the type becomes an ordinary argument, `α` (read "alpha"), in round
brackets: what must every call write, and what is the type of a type? Last, the same argument in
curly braces: what does Lean work out by itself? And what does a type not say?
-/
namespace TypeAsArgument

/-- Add an exclamation mark to the end of a piece of text. -/
def exclaim (s : String) : String := s ++ "!"

/-- Lesson 01-03's `twice`: apply `f` two times, on natural numbers only. -/
def twiceNat (f : Nat → Nat) (x : Nat) : Nat := f (f x)

/--
error: Application type mismatch: The argument
  exclaim
has type
  String → String
but is expected to have type
  Nat → Nat
in the application
  twiceNat exclaim
-/
#guard_msgs in
#eval twiceNat exclaim "hi"

/-- `twice` with the type as an ordinary argument, in round brackets. -/
def twiceExplicit (α : Type) (f : α → α) (x : α) : α := f (f x)

/-- info: 16 -/
#guard_msgs in
#eval twiceExplicit Nat (· + 3) 10

/-- info: "hi!!" -/
#guard_msgs in
#eval twiceExplicit String exclaim "hi"

/-- info: Nat : Type -/
#guard_msgs in
#check Nat

/-- info: String : Type -/
#guard_msgs in
#check String

/-- `twice` with the type in curly braces: Lean fills it in. -/
def twice {α : Type} (f : α → α) (x : α) : α := f (f x)

/-- info: twice exclaim : String → String -/
#guard_msgs in
#check twice exclaim

/-- A wrong `twice` that ignores `f` and returns `x`. Does its type give it away? -/
def ignoresF {α : Type} (_f : α → α) (x : α) : α := x

/-- info: @ignoresF : {α : Type} → (α → α) → α → α -/
#guard_msgs in
#check @ignoresF

end TypeAsArgument
