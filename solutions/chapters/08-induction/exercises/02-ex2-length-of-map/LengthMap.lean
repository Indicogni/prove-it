-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LengthMap
Core 08-02-ex2 (code variant). `map f xs` applies `f` to every element of `xs`, and a program
that relies on it keeps one output per input. The worked proof of `length_append` is supplied as
a model; you prove that `map` keeps the length, by induction on the list. The functions are this
file's own; nothing here is about Lean's `List.map` or `List.length`.
-/
namespace LengthMap

/-- The number of elements: none in `[]`, one more than the rest in `x :: rest`. -/
def length {α : Type} : List α → Nat
  | [] => 0
  | _ :: rest => length rest + 1

/-- Join two lists: the elements of the first, then the elements of the second. -/
def append {α : Type} : List α → List α → List α
  | [], ys => ys
  | x :: rest, ys => x :: append rest ys

/-- The model: joining two lists adds their lengths (lesson 08-02, `examples/LengthAppend.lean`). -/
theorem length_append {α : Type} (xs ys : List α) :
    length (append xs ys) = length xs + length ys := by
  induction xs with
  | nil =>
    rw [append, length]
    omega
  | cons x rest ih =>
    rw [append, length, length, ih]
    omega

/-- Apply `f` to every element, in order: `[]` stays `[]`, and `x :: rest` becomes
`f x :: map f rest`. -/
def map {α β : Type} (f : α → β) : List α → List β
  | [] => []
  | x :: rest => f x :: map f rest

/-- `map` keeps the number of elements: one output for each input. -/
theorem length_map {α β : Type} (f : α → β) (xs : List α) : length (map f xs) = length xs := by
  -- >>> GAP g1 (core): one output per input, for every list `xs`.
  induction xs with
  | nil =>
    rw [map, length, length]
  | cons x rest ih =>
    rw [map, length, length, ih]
  -- <<< GAP g1

end LengthMap
