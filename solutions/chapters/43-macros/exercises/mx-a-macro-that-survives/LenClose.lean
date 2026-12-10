-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LenClose
Mixed item: a tactic `len_close` for facts about the lengths of lists built with `++` and `::`.
Its body names every lemma it rewrites with, so its behaviour does not depend on which lemmas
happen to be tagged `@[simp]`. The theorems below are proved by your tactic; the course's hidden
checks use it on length facts you have not seen. The file says nothing about what the lists
contain, only how long they are.
-/
namespace LenClose

-- >>> GAP s1 (mixed): the tactic `len_close`.
macro "len_close" : tactic =>
  `(tactic| (simp only [List.length_append, List.length_cons, List.length_nil] <;> omega))
-- <<< GAP s1

/-- Putting one value between two lists adds one to their lengths. -/
theorem append_cons_length (xs ys : List Nat) :
    (xs ++ 1 :: ys).length = xs.length + ys.length + 1 := by
  -- >>> GAP g1 (mixed): one step, your tactic.
  len_close
  -- <<< GAP g1

/-- Joining three lists adds their lengths, in any order. -/
theorem three_lists (xs ys zs : List Nat) :
    (xs ++ ys ++ zs).length = zs.length + ys.length + xs.length := by
  -- >>> GAP g2 (mixed): one step, your tactic.
  len_close
  -- <<< GAP g2

/-- A list of three values, padded with a zero at each end, has five. -/
theorem pad_length (xs : List Nat) (h : xs.length = 3) : (0 :: xs ++ [0]).length = 5 := by
  -- >>> GAP g3 (mixed): one step, your tactic.
  len_close
  -- <<< GAP g3

end LenClose
