-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace StackPatterns.Hidden

-- @lesson 44-05
/-- Three pushes add three items. -/
theorem size_three_pushes (a b c : Nat) (s : List Nat) :
    size (push a (push b (push c s))) = size s + 3 := by
  grind

-- @lesson 44-05
/-- A pop between two pushes. -/
theorem pop_between (a b : Nat) (s : List Nat) : pop (push a (pop (push b s))) = s := by
  grind

-- @lesson 44-05
/-- A push onto the empty-sized stack. -/
theorem size_push_of_zero (a : Nat) (s : List Nat) (h : size s = 0) : size (push a s) = 1 := by
  grind

-- @lesson 44-05
/-- A pop after two pushes leaves one more item than before. -/
theorem size_pop_push_push (a b : Nat) (s : List Nat) :
    size (pop (push a (push b s))) = size s + 1 := by
  grind

-- @lesson 44-05
/-- Two pops of a stack known to be two pushes. -/
theorem pop_pop_of_eq (a b : Nat) (s t : List Nat) (h : t = push a (push b s)) : pop (pop t) = s := by
  grind

-- @lesson 44-05
/-- A stack that is a push is not empty. -/
theorem size_pos_of_eq (a : Nat) (s t : List Nat) (h : push a s = t) : 0 < size t := by
  grind

end StackPatterns.Hidden
