-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RevAccAppend
Core exercise (code lens) for lesson 08-04. `revAcc_eq`, proved in full as a model, relates the
fast reverse to the plain one for every accumulator. The new statement streams two chunks of a list
through the same loop, one after the other. It says nothing about speed or memory.
-/
namespace RevAccAppend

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

/-- Joining is associative: the brackets do not matter. -/
theorem append_assoc {α : Type} (xs ys zs : List α) :
    append (append xs ys) zs = append xs (append ys zs) := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
    rw [append, append, append, ih]

/-- The model: the fast reverse, started at any accumulator, is the plain reverse joined to that
accumulator. Read how the induction treats `acc`. -/
theorem revAcc_eq {α : Type} (xs acc : List α) :
    revAcc xs acc = append (reverse xs) acc := by
  induction xs generalizing acc with
  | nil => rfl
  | cons x rest ih =>
    rw [revAcc, ih, reverse, append_assoc]
    rfl

/-- Streaming two chunks through the loop: reversing `xs` then `ys` onto `acc` is the same as
reversing their join onto `acc`. -/
theorem revAcc_append {α : Type} (xs ys acc : List α) :
    revAcc (append xs ys) acc = revAcc ys (revAcc xs acc) := by
  -- >>> GAP g1 (core): the two chunks in turn give the same result as the joined list.
  induction xs generalizing acc with
  | nil =>
    rw [append, revAcc]
  | cons x rest ih =>
    rw [append, revAcc, revAcc, ih]
  -- <<< GAP g1

end RevAccAppend
