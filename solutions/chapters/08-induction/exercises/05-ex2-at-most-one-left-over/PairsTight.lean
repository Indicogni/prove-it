-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PairsTight
Core exercise (code lens) for lesson 08-05. `pairs_le` says the pairs never use more elements
than the list has; it is proved for you with `fun_induction` and one `case` block per case.
`pairs_tight` says the other half: at most one element is left over. Prove it the same way,
written in the `with` form. Together the two pin `pairs xs` down to half the length, rounded
down; they say nothing about which elements end up paired.
-/
namespace PairsTight

/-- The number of elements: none in `[]`, one more than the rest in `x :: rest`. -/
def length {α : Type} : List α → Nat
  | [] => 0
  | _ :: rest => length rest + 1

/-- Pairs taken from the front, two elements at a time; a last odd element is left over. -/
def pairs {α : Type} : List α → Nat
  | [] => 0
  | [_] => 0
  | _ :: _ :: rest => pairs rest + 1

/-- Each pair uses two elements, so twice the number of pairs is at most the length. Worked for
you, as in the lesson: one `case` block per equation of `pairs`, and the last case has a
hypothesis about `rest`. -/
theorem pairs_le {α : Type} (xs : List α) : 2 * pairs xs ≤ length xs := by
  fun_induction pairs xs
  case case1 =>
    rw [length]
    omega
  case case2 x =>
    rw [length, length]
    omega
  case case3 x y rest ih =>
    rw [length, length]
    omega

/-- At most one element is left over after the pairs are taken. -/
theorem pairs_tight {α : Type} (xs : List α) : length xs ≤ 2 * pairs xs + 1 := by
  -- >>> GAP g1 (core): follow the recursion of `pairs`, then close each case.
  fun_induction pairs xs with
  | case1 =>
    rw [length]
    omega
  | case2 x =>
    rw [length, length]
    omega
  | case3 x y rest ih =>
    rw [length, length]
    omega
  -- <<< GAP g1

end PairsTight
