-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OffByOneCaught
Lesson 22-04's error. Completeness for the teammate's binary search, `bsearchFast` from the
hook: if the target is in the cells `lo` to `hi - 1` of a sorted array, the search returns
something. The proof that works for `bsearch` is replayed, step lemmas and all, and the one goal
it cannot close is left open after clearing the hypotheses it does not need. What is that goal, and which cell does
it say the search skipped?
-/
namespace OffByOneCaught

/-- The teammate's binary search from `NoneIsNotAbsent`: when the middle cell is too big, it
searches the cells `lo` to `mid - 2`. -/
def bsearchFast (arr : Array Nat) (target : Nat) (lo hi : Nat) (hHi : hi ≤ arr.size) :
    Option (Fin arr.size) :=
  if hLo : lo < hi then
    let mid := lo + (hi - lo) / 2
    have hMid : mid < arr.size := by omega
    if arr[mid] == target then
      some ⟨mid, hMid⟩
    else if arr[mid] < target then
      bsearchFast arr target (mid + 1) hi hHi
    else
      bsearchFast arr target lo (mid - 1) (by omega)
  else
    none
termination_by hi - lo
decreasing_by
  all_goals omega

/-- The array is sorted: an earlier cell is at most a later one. -/
def SortedArr (arr : Array Nat) : Prop :=
  ∀ i j (hi : i < arr.size) (hj : j < arr.size), i ≤ j → arr[i] ≤ arr[j]

/-- The search can still answer on the window `lo` to `hi - 1`: the array is sorted, and the
target sits in a cell `j` of the window. -/
def Findable (arr : Array Nat) (target lo hi : Nat) : Prop :=
  SortedArr arr ∧ ∃ j, ∃ hj : j < arr.size, lo ≤ j ∧ j < hi ∧ arr[j] = target

/-- The step of `case2`, as in `bsearch`. -/
theorem findable_right (arr : Array Nat) (target lo hi mid : Nat) (hMid : mid < arr.size)
    (hLt : arr[mid] < target) (hF : Findable arr target lo hi) :
    Findable arr target (mid + 1) hi := by
  obtain ⟨hSorted, j, hj, hlo, hhi, hval⟩ := hF
  refine ⟨hSorted, j, hj, ?_, hhi, hval⟩
  by_cases hjm : j ≤ mid
  · have := hSorted j mid hj hMid hjm
    omega
  · omega

/-- The step of `case3`, for the window `bsearchFast` hands on: `lo` to `mid - 2`. -/
theorem findable_left_fast (arr : Array Nat) (target lo hi mid : Nat) (hMid : mid < arr.size)
    (hNe : ¬(arr[mid] == target) = true) (hGe : ¬arr[mid] < target)
    (hF : Findable arr target lo hi) : Findable arr target lo (mid - 1) := by
  obtain ⟨hSorted, j, hj, hlo, hhi, hval⟩ := hF
  refine ⟨hSorted, j, hj, hlo, ?_, hval⟩
  by_cases hjm : mid ≤ j
  · have := hSorted mid j hMid hj hjm
    simp at hNe
    omega
  · clear hSorted hval hNe hGe hj hMid hhi hlo -- @at k1

theorem bsearchFast_complete (arr : Array Nat) (target : Nat) (lo hi : Nat)
    (hHi : hi ≤ arr.size) :
    Findable arr target lo hi → bsearchFast arr target lo hi hHi ≠ none := by
  fun_induction bsearchFast arr target lo hi hHi with
  | case1 lo hi hHi hLo mid hMid hEq =>
    intro hF h
    cases h
  | case2 lo hi hHi hLo mid hMid hNe hLt ih =>
    intro hF
    exact ih (findable_right arr target lo hi mid hMid hLt hF)
  | case3 lo hi hHi hLo mid hMid hNe hGe ih =>
    intro hF
    exact ih (findable_left_fast arr target lo hi mid hMid hNe hGe hF)
  | case4 lo hi hHi hLo =>
    intro hF
    obtain ⟨hSorted, j, hj, hlo, hhi, hval⟩ := hF
    omega

end OffByOneCaught
