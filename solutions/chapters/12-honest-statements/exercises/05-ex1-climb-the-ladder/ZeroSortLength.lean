-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ZeroSortLength
Warm-up for lesson 12-05. A teammate's file: a helper about `zeroSort`, and a theorem about joined
lists that uses the helper. The helper's proof is missing. Which theorems does the gap reach, and
which command shows it? The file says nothing about sorting: `zeroSort` keeps only the length.
-/
namespace ZeroSortLength

/-- As many zeros as `xs` has elements. -/
def zeroSort (xs : List Nat) : List Nat := List.replicate xs.length 0

-- >>> GAP g1 (warm-up): the helper: zeroSort keeps the length of its input.
theorem zeroSort_length (xs : List Nat) : (zeroSort xs).length = xs.length := by
  unfold zeroSort
  simp
-- <<< GAP g1

/-- The teammate's theorem: on two lists joined with `++`, `zeroSort` returns as many zeros as the
two lists have elements together. Its proof uses the helper and has no `sorry` of its own. -/
theorem zeroSort_append_length (xs ys : List Nat) :
    (zeroSort (xs ++ ys)).length = xs.length + ys.length := by
  have h := zeroSort_length (xs ++ ys)
  have hj := List.length_append (as := xs) (bs := ys)
  omega

end ZeroSortLength
