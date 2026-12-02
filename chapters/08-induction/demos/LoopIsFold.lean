-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# LoopIsFold
The accumulator loops of lesson 08-04 have a name in Lean's library: `List.foldl`, the left fold.
It starts from a value and combines it with each element of a list, from the left. A running total
over a list is `List.foldl (· + ·)`, and the fast reverse is `List.foldl` with "put in front". Both
facts are proved here the way lesson 08-04 proves its loops: by induction on the list, generalizing
the accumulator. Read-only, because `List.foldl` and the `xs.foldl` notation are not introduced in
the course yet; the lesson shows this file in a `:::deeper` fold only.
-/
namespace LoopIsFold

/-- info: List.foldl.{u, v} {α : Type u} {β : Type v} (f : α → β → α) (init : α) : List β → α -/
#guard_msgs in
#check List.foldl

/-- A running total over a list: add each amount to `acc`, then go on with the rest. -/
def sumAcc : List Nat → Nat → Nat
  | [], acc => acc
  | x :: rest, acc => sumAcc rest (acc + x)

/-- info: [6, 6] -/
#guard_msgs in
#eval [sumAcc [1, 2, 3] 0, [1, 2, 3].foldl (· + ·) 0]

/-- The running total is the library's left fold with `+`, from any starting total. -/
theorem sumAcc_foldl (xs : List Nat) (acc : Nat) : sumAcc xs acc = xs.foldl (· + ·) acc := by
  induction xs generalizing acc with -- @at f1 -- @safe
  | nil => rfl -- @at f2 -- @safe
  | cons x rest ih =>
    rw [sumAcc] -- @at f3 -- @safe
    rw [ih] -- @at f4 -- @safe
    rfl -- @at f5 -- @safe

/-- Reverse with an accumulator: move each element onto the front of `acc`. -/
def revAcc {α : Type} : List α → List α → List α
  | [], acc => acc
  | x :: rest, acc => revAcc rest (x :: acc)

/-- The fast reverse is the left fold that puts each element in front of the accumulator. -/
theorem revAcc_foldl {α : Type} (xs acc : List α) :
    revAcc xs acc = xs.foldl (fun acc x => x :: acc) acc := by
  induction xs generalizing acc with
  | nil => rfl
  | cons x rest ih =>
    rw [revAcc, ih]
    rfl

end LoopIsFold
