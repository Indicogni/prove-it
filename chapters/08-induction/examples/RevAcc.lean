-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RevAcc
The fast reverse, `revAcc`, moves each element onto an accumulator; the plain `reverse` reverses
the rest and puts the first element at the end. The proof relates the two for every accumulator,
first with `induction … generalizing`, then by hand with `revert` and `intro`. Every step carries
its SAFE or CHOICE label for Proof Theater (lesson 08-04). The functions are this file's own, not
Lean's `List.reverse`, and nothing here measures speed or memory.
-/
namespace RevAcc

/-- Join two lists: the elements of the first, then the elements of the second. -/
def append {α : Type} : List α → List α → List α
  | [], ys => ys
  | x :: rest, ys => x :: append rest ys

/-- Reverse a list: reverse the rest, then put the first element at the end. -/
def reverse {α : Type} : List α → List α
  | [] => []
  | x :: rest => append (reverse rest) [x]

/-- Reverse with an accumulator: move each element onto the front of `acc`. -/
def revAcc {α : Type} : List α → List α → List α
  | [], acc => acc
  | x :: rest, acc => revAcc rest (x :: acc)

/-- Joining the empty list on the right changes nothing. -/
theorem append_nil {α : Type} (xs : List α) : append xs [] = xs := by
  induction xs with -- @at a1 -- @safe
  | nil => rfl -- @at a2 -- @safe
  | cons x rest ih =>
    rw [append, ih] -- @at a3 -- @safe

/-- Joining is associative: the brackets do not matter. -/
theorem append_assoc {α : Type} (xs ys zs : List α) :
    append (append xs ys) zs = append xs (append ys zs) := by
  induction xs with -- @at b1 -- @safe
  | nil => rfl -- @at b2 -- @safe
  | cons x rest ih =>
    rw [append, append, append, ih] -- @at b3 -- @safe

/-- The fast reverse, started at any accumulator, is the plain reverse joined to that
accumulator. Which accumulator does the step case need the hypothesis for? -/
theorem revAcc_eq {α : Type} (xs acc : List α) :
    revAcc xs acc = append (reverse xs) acc := by
  induction xs generalizing acc with -- @at s1 -- @safe
  | nil => rfl -- @at s2 -- @safe
  | cons x rest ih =>
    rw [revAcc] -- @at s3 -- @safe
    rw [ih] -- @at s4 -- @safe
    rw [reverse, append_assoc] -- @at s5 -- @safe
    rfl -- @at s6 -- @safe

/-- Started at the empty list, the fast reverse is the plain reverse. -/
theorem revAcc_nil {α : Type} (xs : List α) : revAcc xs [] = reverse xs := by
  rw [revAcc_eq, append_nil] -- @at n1 -- @safe

/-- A caller knows the accumulator is empty (`h`). Once `rw [h]` has used that fact, `clear`
tidies the context: first `h`, then `acc`, which nothing mentions any more. -/
theorem revAcc_of_empty {α : Type} (xs acc : List α) (h : acc = []) :
    revAcc xs acc = reverse xs := by
  rw [h] -- @at k1 -- @safe
  clear h -- @at k2 -- @choice
  clear acc -- @at k3 -- @choice
  rw [revAcc_eq, append_nil] -- @at k4 -- @safe

/-- The same theorem by hand: put `acc` back into the goal, induct, then take `acc` again in
each case. -/
theorem revAcc_eq_by_hand {α : Type} (xs acc : List α) :
    revAcc xs acc = append (reverse xs) acc := by
  revert acc -- @at h1 -- @safe
  induction xs with -- @at h2 -- @safe
  | nil =>
    intro acc -- @at h3 -- @safe
    rfl -- @at h4 -- @safe
  | cons x rest ih =>
    intro acc -- @at h5 -- @safe
    rw [revAcc, ih, reverse, append_assoc] -- @at h6 -- @safe
    rfl -- @at h7 -- @safe

end RevAcc
