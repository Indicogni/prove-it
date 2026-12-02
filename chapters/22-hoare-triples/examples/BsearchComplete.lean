-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BsearchComplete
Lesson 22-04's worked proofs. The binary search over sorted timestamps, proved in two directions:
an answer it gives is a cell that holds the target, inside the window it was asked to search; and
a target that sits in that window of a sorted array gets an answer. Which of the four branches of
the search needs the array to be sorted, and what is left to prove in the branch that gives up?
-/
namespace BsearchComplete

/-- Binary search for `target` in the cells `lo` to `hi - 1` of a sorted array. -/
def bsearch (arr : Array Nat) (target : Nat) (lo hi : Nat) (hHi : hi ≤ arr.size) :
    Option (Fin arr.size) :=
  if hLo : lo < hi then
    let mid := lo + (hi - lo) / 2
    have hMid : mid < arr.size := by omega
    if arr[mid] == target then
      some ⟨mid, hMid⟩
    else if arr[mid] < target then
      bsearch arr target (mid + 1) hi hHi
    else
      bsearch arr target lo mid (by omega)
  else
    none
termination_by hi - lo
decreasing_by
  all_goals omega

/-- The array is sorted: an earlier cell is at most a later one. -/
def SortedArr (arr : Array Nat) : Prop :=
  ∀ i j (hi : i < arr.size) (hj : j < arr.size), i ≤ j → arr[i] ≤ arr[j]

/-- Sorted request timestamps, in milliseconds. -/
def stamps : Array Nat := #[3, 8, 15, 21, 40]

-- The first call on the whole of `stamps`: its middle index, and the value in that cell.
#eval 0 + (5 - 0) / 2 -- @at m1
#eval stamps[2] -- @at m2

/-- The same timestamps, out of order. -/
def shuffled : Array Nat := #[8, 3, 40, 15, 21]

/-- The window's end, 5, is within `stamps`: the proof each call of the search asks for. -/
theorem stamps_size : 5 ≤ stamps.size := Nat.le_refl 5

/-- The same bound for `shuffled`. -/
theorem shuffled_size : 5 ≤ shuffled.size := Nat.le_refl 5

-- Two runs: a timestamp in the log, and the same search on the same values out of order.
#eval bsearch stamps 21 0 5 stamps_size -- @at r1
#eval bsearch shuffled 8 0 5 shuffled_size -- @at u1

/-- Soundness, with the window: an answer is a cell that holds the target, and it lies in the
cells `lo` to `hi - 1` that the call was asked to search. -/
theorem bsearch_sound (arr : Array Nat) (target : Nat) (lo hi : Nat)
    (hHi : hi ≤ arr.size) (idx : Fin arr.size)
    (hFound : bsearch arr target lo hi hHi = some idx) :
    arr[idx] = target ∧ lo ≤ idx.val ∧ idx.val < hi := by
  fun_induction bsearch arr target lo hi hHi generalizing idx with
  | case1 lo hi hHi hLo mid hMid hEq =>
    cases hFound -- @at s1
    refine ⟨?_, ?_, ?_⟩ -- @at s2
    · simpa using hEq -- @at s3
    · show lo ≤ lo + (hi - lo) / 2 -- @at s4
      omega
    · show lo + (hi - lo) / 2 < hi
      omega
  | case2 lo hi hHi hLo mid hMid hNe hLt ih =>
    obtain ⟨hVal, hGe, hLtHi⟩ := ih idx hFound -- @at s5
    refine ⟨hVal, ?_, hLtHi⟩
    omega
  | case3 lo hi hHi hLo mid hMid hNe hGe ih =>
    obtain ⟨hVal, hLe, hLtMid⟩ := ih idx hFound
    refine ⟨hVal, hLe, ?_⟩
    omega
  | case4 lo hi hHi hLo =>
    cases hFound -- @at s6

/-- Completeness: if the target sits in a cell `j` between `lo` and `hi - 1` of a sorted array,
the search returns something. -/
theorem bsearch_complete (arr : Array Nat) (target : Nat) (lo hi : Nat)
    (hHi : hi ≤ arr.size) (hSorted : SortedArr arr)
    (j : Nat) (hj : j < arr.size) (hlo : lo ≤ j) (hhi : j < hi) (hval : arr[j] = target) :
    bsearch arr target lo hi hHi ≠ none := by
  fun_induction bsearch arr target lo hi hHi with
  | case1 lo hi hHi hLo mid hMid hEq =>
    intro h -- @at c1
    cases h
  | case2 lo hi hHi hLo mid hMid hNe hLt ih =>
    apply ih -- @at c2
    · by_cases hjm : j ≤ mid -- @at c3
      · have := hSorted j mid hj hMid hjm -- @at c4
        omega
      · omega
    · exact hhi
  | case3 lo hi hHi hLo mid hMid hNe hGe ih =>
    apply ih -- @at c5
    · exact hlo
    · by_cases hjm : mid ≤ j -- @at c8
      · have := hSorted mid j hMid hj hjm
        have hEq : arr[mid] = target := by omega
        simp [hEq] at hNe -- @at c6
      · omega
  | case4 lo hi hHi hLo =>
    omega -- @at c7

end BsearchComplete
