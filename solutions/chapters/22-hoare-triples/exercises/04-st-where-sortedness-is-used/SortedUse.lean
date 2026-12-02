-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SortedUse
Read-the-state item for lesson 22-04. The completeness proof of the lesson's binary search is
supplied, with anchors `c1` to `c7`. Read the state before the anchored lines of `case3` and
`case4`, answer in `ANSWERS.toml`, then use the theorem to show that every timestamp of a sorted
log can be found.
-/
namespace SortedUse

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

/-- Completeness, as in the lesson: if the target sits in a cell `j` between `lo` and `hi - 1` of
a sorted array, the search returns something. Supplied. -/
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
      · have := hSorted j mid hj hMid hjm
        omega
      · omega -- @at c8
    · exact hhi
  | case3 lo hi hHi hLo mid hMid hNe hGe ih =>
    apply ih -- @at c4
    · exact hlo
    · by_cases hjm : mid ≤ j -- @at c5
      · have := hSorted mid j hMid hj hjm
        have hEq : arr[mid] = target := by omega
        simp [hEq] at hNe -- @at c6
      · omega
  | case4 lo hi hHi hLo =>
    omega -- @at c7

/-- Every timestamp of a sorted log can be found: searching the whole array for the value of any
of its cells returns something. -/
theorem bsearch_finds (arr : Array Nat) (hSorted : SortedArr arr) (j : Nat) (hj : j < arr.size) :
    bsearch arr arr[j] 0 arr.size (Nat.le_refl arr.size) ≠ none := by
  -- >>> GAP g1 (read-state): apply the completeness theorem with the whole array as the window.
  exact bsearch_complete arr _ 0 arr.size (Nat.le_refl arr.size) hSorted j hj
    (Nat.zero_le j) hj rfl
  -- <<< GAP g1

/-- Witness: `bsearch_finds` applied to the sorted timestamps and their cell 1. The sortedness of
`stamps` is checked cell by cell with `decide`. -/
theorem bsearch_finds_witness :
    bsearch stamps stamps[1] 0 stamps.size (Nat.le_refl stamps.size) ≠ none := by
  apply bsearch_finds stamps
  have h : ∀ i (hi : i < stamps.size) j (hj : j < stamps.size), i ≤ j →
      stamps[i] ≤ stamps[j] := by
    decide
  intro i j hi hj hij
  exact h i hi j hj hij

end SortedUse
