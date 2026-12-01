-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FillAlpha
Four short definitions built from functions whose type argument `α` (read "alpha") sits in curly
braces. In the first two you fill `α` by hand; in the last two you let Lean fill
it. You write only the part after `:=`.
-/
namespace FillAlpha

/-- The constant function: `always n` takes one more argument, of any type `α`, ignores it, and
returns `n`. -/
def always {α : Type} (n : Nat) : α → Nat := fun _ => n

/-- Apply `f` two times, for values of any type `α`. -/
def twice {α : Type} (f : α → α) (x : α) : α := f (f x)

/-- Add an exclamation mark to the end of a piece of text. -/
def exclaim (s : String) : String := s ++ "!"

/-- `doubleInt n` is `n + n`, on the integers. -/
def doubleInt (n : Int) : Int := n + n

/-- Ignores a piece of text and returns 5. Build it from `always`, and give `α` by name. -/
def fiveForText : String → Nat :=
  -- >>> GAP g1 (warm-up): ignore a String and return 5; give α by name
  always (α := String) 5
  -- <<< GAP g1

/-- Ignores a `Bool` and returns 5. Build it from `always`, and give `α` with `@`. -/
def fiveForBool : Bool → Nat :=
  -- >>> GAP g2 (warm-up): ignore a Bool and return 5; give α with @
  @always Bool 5
  -- <<< GAP g2

/-- Adds two exclamation marks to the end of a piece of text. Build it from `twice` and
`exclaim`, and let Lean fill `α`. -/
def shout : String → String :=
  -- >>> GAP g3 (warm-up): add two exclamation marks; let Lean fill α
  twice exclaim
  -- <<< GAP g3

/-- Multiplies an integer by four. Build it from `twice` and `doubleInt`, and let Lean fill `α`. -/
def quadrupleInt : Int → Int :=
  -- >>> GAP g4 (warm-up): four times the integer; let Lean fill α
  twice doubleInt
  -- <<< GAP g4

end FillAlpha
