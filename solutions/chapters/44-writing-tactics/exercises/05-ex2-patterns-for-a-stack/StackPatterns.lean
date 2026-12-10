-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StackPatterns
Core (code) for lesson 44-05: a stack kept as a list, three operations on it, and two proved
lemmas that `grind` does not use on its own. Which term should make `grind` use each lemma? The
course's hidden checks call `grind` on stack facts this file does not state.
-/
namespace StackPatterns

/-- Put an item on top of the stack. -/
def push (x : Nat) (s : List Nat) : List Nat := x :: s

/-- Remove the top item; the empty stack stays empty. -/
def pop (s : List Nat) : List Nat := s.tail

/-- How many items the stack holds. -/
def size (s : List Nat) : Nat := s.length

/-- A push adds one item. -/
theorem size_push (x : Nat) (s : List Nat) : size (push x s) = size s + 1 := by
  unfold size push
  simp

/-- A pop undoes a push. -/
theorem pop_push (x : Nat) (s : List Nat) : pop (push x s) = s := by
  unfold pop push
  simp

-- >>> GAP helpers (core): `grind_pattern` lines that tell `grind` when to use `size_push` and `pop_push`.
grind_pattern size_push => size (push x s)
grind_pattern pop_push => pop (push x s)
-- <<< GAP helpers

/-- Two pushes add two items. -/
theorem size_push_push (x y : Nat) (s : List Nat) : size (push x (push y s)) = size s + 2 := by
  -- >>> GAP g1 (core): one step: `grind`.
  grind
  -- <<< GAP g1

/-- A stack of three becomes a stack of four. -/
theorem size_push_of_three (x : Nat) (s : List Nat) (h : size s = 3) : size (push x s) = 4 := by
  -- >>> GAP g2 (core): one step: `grind`.
  grind
  -- <<< GAP g2

/-- Two pops undo two pushes. -/
theorem pop_pop_push_push (x y : Nat) (s : List Nat) : pop (pop (push x (push y s))) = s := by
  -- >>> GAP g3 (core): one step: `grind`.
  grind
  -- <<< GAP g3

/-- The pushed stack has a name here, `t`; a pop of it has the old size. -/
theorem size_pop_of_eq (x : Nat) (s t : List Nat) (h : t = push x s) : size (pop t) = size s := by
  -- >>> GAP g4 (core): one step: `grind`.
  grind
  -- <<< GAP g4

/-- `size_push_of_three` applies: its hypothesis can be met. -/
theorem size_push_of_three_witness : size (push 9 [1, 2, 3]) = 4 :=
  size_push_of_three 9 [1, 2, 3] (by decide)

/-- `size_pop_of_eq` applies: its hypothesis can be met. -/
theorem size_pop_of_eq_witness : size (pop (push 9 [1, 2])) = size [1, 2] :=
  size_pop_of_eq 9 [1, 2] (push 9 [1, 2]) rfl

end StackPatterns
