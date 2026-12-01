-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LengthAppend
The length of a join of two lists, proved by induction on a list. The functions are this file's
own, written the way 02-03 wrote them, so the goals show their recursion plainly. Every step
carries its SAFE or CHOICE label for Proof Theater (lesson 08-02). Nothing here is about Lean's
`++` or `List.length`.
-/
namespace LengthAppend

/-- The number of elements: none in `[]`, one more than the rest in `x :: rest`. -/
def length {α : Type} : List α → Nat
  | [] => 0
  | _ :: rest => length rest + 1

/-- Join two lists: the elements of the first, then the elements of the second. -/
def append {α : Type} : List α → List α → List α
  | [], ys => ys
  | x :: rest, ys => x :: append rest ys

/-- Joining two lists adds their lengths. Which of the two lists does the proof take apart, and
what does each case get to assume? -/
theorem length_append {α : Type} (xs ys : List α) :
    length (append xs ys) = length xs + length ys := by
  induction xs with -- @at s1 -- @safe
  | nil =>
    rw [append, length] -- @at s2 -- @safe
    omega -- @at s3 -- @safe
  | cons x rest ih =>
    rw [append] -- @at s4 -- @safe
    rw [length] -- @at s5 -- @safe
    rw [length] -- @at s6 -- @safe
    rw [ih] -- @at s7 -- @safe
    omega -- @at s8 -- @safe

end LengthAppend
