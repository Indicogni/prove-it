-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PairsFun
`pairs xs` takes elements from the front of a list, two at a time, and its recursive call skips
two elements. The proof follows that recursion with `fun_induction`: one case per equation of
`pairs`. What does each case know, and what must it show? It says nothing about which elements
end up paired.
-/
namespace PairsFun

/-- The number of elements: none in `[]`, one more than the rest in `x :: rest`. -/
def length {α : Type} : List α → Nat
  | [] => 0
  | _ :: rest => length rest + 1

/-- Pairs taken from the front, two elements at a time; a last odd element is left over. -/
def pairs {α : Type} : List α → Nat
  | [] => 0                          -- case1
  | [_] => 0                         -- case2
  | _ :: _ :: rest => pairs rest + 1 -- case3

/-- Each pair uses two elements, so twice the number of pairs is at most the length. -/
theorem pairs_le {α : Type} (xs : List α) : 2 * pairs xs ≤ length xs := by
  fun_induction pairs xs -- @at s1 -- @safe
  case case1 =>
    rw [length] -- @at s2 -- @safe
    omega -- @at s3 -- @safe
  case case2 x =>
    rw [length, length] -- @at s4 -- @safe
    omega -- @at s5 -- @safe
  case case3 x y rest ih =>
    rw [length, length] -- @at s6 -- @safe
    omega -- @at s7 -- @safe

end PairsFun
