-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OffByOneCaught
Lesson 22-04's error. Completeness for the teammate's binary search, `bsearchFast` from the
hook: if the target is in the cells `lo` to `hi - 1` of a sorted array, the search returns
something. The proof that works for `bsearch` is replayed, and the one goal it cannot close is
left open after clearing the hypotheses it does not need. What is that goal, and which cell does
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

theorem bsearchFast_complete (arr : Array Nat) (target : Nat) (lo hi : Nat)
    (hHi : hi ≤ arr.size) (hSorted : SortedArr arr)
    (j : Nat) (hj : j < arr.size) (hlo : lo ≤ j) (hhi : j < hi) (hval : arr[j] = target) :
    bsearchFast arr target lo hi hHi ≠ none := by
  fun_induction bsearchFast arr target lo hi hHi with
  | case1 lo hi hHi hLo mid hMid hEq =>
    intro h
    cases h
  | case2 lo hi hHi hLo mid hMid hNe hLt ih =>
    apply ih
    · by_cases hjm : j ≤ mid
      · have := hSorted j mid hj hMid hjm
        omega
      · omega
    · exact hhi
  | case3 lo hi hHi hLo mid hMid hNe hGe ih =>
    apply ih
    · exact hlo
    · by_cases hjm : mid ≤ j
      · have := hSorted mid j hMid hj hjm
        simp at hNe
        omega
      · clear ih hSorted hval hNe hGe hj hHi hMid -- @at k1
  | case4 lo hi hHi hLo =>
    omega

end OffByOneCaught
