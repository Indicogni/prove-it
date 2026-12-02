-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MiddleCellClash
Lesson 22-04's display of one state. The completeness proof of `examples/BsearchComplete.lean`,
unchanged except for one `clear` line in `case3`: in the branch where the target's cell is at or
right of the middle, it removes the hypotheses that branch no longer needs, so the state shows
only the two that clash.
-/
namespace MiddleCellClash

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

/-- Completeness: if the target sits in a cell `j` between `lo` and `hi - 1` of a sorted array,
the search returns something. -/
theorem bsearch_complete (arr : Array Nat) (target : Nat) (lo hi : Nat)
    (hHi : hi ≤ arr.size) (hSorted : SortedArr arr)
    (j : Nat) (hj : j < arr.size) (hlo : lo ≤ j) (hhi : j < hi) (hval : arr[j] = target) :
    bsearch arr target lo hi hHi ≠ none := by
  fun_induction bsearch arr target lo hi hHi with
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
        have hEq : arr[mid] = target := by omega
        clear ih this hjm hhi hlo hGe hval hj hSorted hLo hHi
        simp [hEq] at hNe -- @at k1
      · omega
  | case4 lo hi hHi hLo =>
    omega

end MiddleCellClash
