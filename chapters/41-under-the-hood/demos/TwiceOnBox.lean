-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwiceOnBox
Lesson 41-01's read-the-state item. `twiceT` is `twice` with its type parameter restricted to
`{α : Type}`, and `natBox` is a `Box`, a structure that stores a type. What happens when `twiceT`
is applied to `natBox`? Read the message: which floor does the argument's type live on, and which
floor does the parameter accept?
-/
namespace TwiceOnBox

universe u

/-- A structure that stores a type as one of its fields, and a value of that type. -/
structure Box where
  carrier : Type
  val : carrier

/-- The numbers, with the value 3. -/
def natBox : Box := ⟨Nat, 3⟩

/-- Apply `f` two times; the type of the argument must live in `Type`. -/
def twiceT {α : Type} (f : α → α) (a : α) : α := f (f a)

def boxTwice := twiceT (fun b => b) natBox

end TwiceOnBox
