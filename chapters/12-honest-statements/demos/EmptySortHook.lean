-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EmptySortHook
The chapter 12 hook, first file. A teammate defines what "sorted" means, writes a sort, and proves
that its output is always sorted. The file builds with no error and no warning. Is `mySort` a
verified sort? What would you run, or write, before you believe it?
-/
namespace EmptySortHook

/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

/-- The teammate's sort. -/
def mySort (_xs : List Nat) : List Nat := []

theorem mySort_sorted (xs : List Nat) : Sorted (mySort xs) := by
  simp [mySort, Sorted]

#eval mySort [3, 1, 2, 1] -- @at emptyOut

end EmptySortHook
