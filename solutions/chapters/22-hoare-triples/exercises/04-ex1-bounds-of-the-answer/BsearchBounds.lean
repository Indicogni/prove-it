-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BsearchBounds
Warm-up for lesson 22-04. The binary search of the lesson, written with the textbook midpoint
`(lo + hi) / 2`. Its soundness theorem says more than "the cell holds the target": the answer also
lies in the window `lo` to `hi - 1` that the call was asked to search. Three of the four cases are
proved for you; you prove the case where the middle cell is the target.
-/
namespace BsearchBounds

/-- Binary search for `target` in the cells `lo` to `hi - 1` of a sorted array, with the middle
index computed as `(lo + hi) / 2`. -/
def bsearchMid (arr : Array Nat) (target : Nat) (lo hi : Nat) (hHi : hi ≤ arr.size) :
    Option (Fin arr.size) :=
  if hLo : lo < hi then
    let mid := (lo + hi) / 2
    have hMid : mid < arr.size := by omega
    if arr[mid] == target then
      some ⟨mid, hMid⟩
    else if arr[mid] < target then
      bsearchMid arr target (mid + 1) hi hHi
    else
      bsearchMid arr target lo mid (by omega)
  else
    none
termination_by hi - lo
decreasing_by
  all_goals omega

/-- Sorted request timestamps, in milliseconds. -/
def stamps : Array Nat := #[3, 8, 15, 21, 40]

/-- Soundness, with the window: an answer is a cell that holds the target, and its index lies
between `lo` and `hi - 1`. -/
theorem bsearchMid_sound (arr : Array Nat) (target : Nat) (lo hi : Nat)
    (hHi : hi ≤ arr.size) (idx : Fin arr.size)
    (hFound : bsearchMid arr target lo hi hHi = some idx) :
    arr[idx] = target ∧ lo ≤ idx.val ∧ idx.val < hi := by
  fun_induction bsearchMid arr target lo hi hHi generalizing idx with
  | case1 lo hi hHi hLo mid hMid hEq =>
    -- >>> GAP g1 (warm-up): the middle cell is the answer; prove its value and both bounds.
    cases hFound
    refine ⟨?_, ?_, ?_⟩
    · simpa using hEq
    · show lo ≤ mid
      omega
    · show mid < hi
      omega
    -- <<< GAP g1
  | case2 lo hi hHi hLo mid hMid hNe hLt ih =>
    obtain ⟨hVal, hGe, hLtHi⟩ := ih idx hFound
    refine ⟨hVal, ?_, hLtHi⟩
    omega
  | case3 lo hi hHi hLo mid hMid hNe hGe ih =>
    obtain ⟨hVal, hLe, hLtMid⟩ := ih idx hFound
    refine ⟨hVal, hLe, ?_⟩
    omega
  | case4 lo hi hHi hLo =>
    cases hFound

/-- Witness: the search for 8 in `stamps` returns cell 1, so the hypothesis `hFound` can hold.
The `apply` line ties the witness to the theorem; the run is unfolded one call at a time. -/
theorem bsearchMid_sound_witness :
    stamps[(⟨1, by decide⟩ : Fin stamps.size)] = 8 ∧ 0 ≤ 1 ∧ 1 < 5 := by
  apply bsearchMid_sound stamps 8 0 5 (by decide) ⟨1, by decide⟩
  rw [bsearchMid]
  simp [stamps]
  rw [bsearchMid]
  simp

end BsearchBounds
