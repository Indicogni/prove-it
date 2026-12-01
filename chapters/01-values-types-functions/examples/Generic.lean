-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Generic
Lesson 01-04: one `twice` for every type. Before each `#eval`, say which type Lean picks for `α`
(read "alpha"), then hover over the function name, or write a `#check` line, to see. `always` and
`firstOf` are two more functions whose type argument sits in curly braces.
-/
namespace Generic

/-- Apply `f` two times, for values of any type `α`. -/
def twice {α : Type} (f : α → α) (x : α) : α := f (f x)

/-- The constant function: `always n` takes one more argument, of any type `α`, ignores it, and
returns `n`. -/
def always {α : Type} (n : Nat) : α → Nat := fun _ => n

/-- The first of two values of the same type `α`. The second, `_`, is an argument the function
never uses. -/
def firstOf {α : Type} (x _ : α) : α := x

/-- Add an exclamation mark to the end of a piece of text. -/
def exclaim (s : String) : String := s ++ "!"

/-- `square n` is `n * n`. -/
def square (n : Nat) : Nat := n * n

-- Which type is `α` here?
#eval twice (· + 3) 10 -- @at nums

-- And here?
#eval twice exclaim "hi" -- @at text

-- `twice square` squares the square.
#eval twice square 3 -- @at fourth

-- The text is ignored. Which type is `α`?
#eval always 7 "ignored" -- @at always

-- Both arguments must have the same type.
#eval firstOf "one" "two" -- @at first

/-- Ignores a `Bool` and returns 7. No argument fixes `α` here; what does? -/
def sevenForBool : Bool → Nat := always 7

#eval sevenForBool false -- @at declared

end Generic
