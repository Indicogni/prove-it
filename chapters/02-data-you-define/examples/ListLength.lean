-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ListLength
Two functions on lists of natural numbers, each defined by one row per way a list can be built:
`length` counts the elements, `append` joins two lists. Each recursive call gets the tail of the
list. Which calls does `length [10, 20, 30]` make, and what stops them?
This file covers lists of `Nat` only; Lean's own `List.length` and `++` work for any element type.
-/
namespace ListLength

/-- The number of elements of a list: none in `[]`, and one more than the tail in `x :: rest`. -/
def length (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | _ :: rest => length rest + 1

/-- Join two lists: the elements of `xs`, then the elements of `ys`. -/
def append (xs ys : List Nat) : List Nat :=
  match xs with
  | [] => ys
  | x :: rest => x :: append rest ys

#eval length [10, 20, 30] -- @at lengthValue
#eval length [] -- @at lengthEmpty
#eval append [1, 2] [3] -- @at appendValue
#eval length (append [1, 2] [3]) -- @at lengthOfAppend

end ListLength
