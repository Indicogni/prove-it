-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MiddleCellClash
Lesson 22-04's display of one state. The step lemma `findable_left` of
`examples/BsearchComplete.lean`, unchanged except for one `clear` line: in the branch where the
target's cell is at or right of the middle, it removes the hypotheses that branch no longer needs,
so the state shows only the two that clash.
-/
namespace MiddleCellClash

/-- The array is sorted: an earlier cell is at most a later one. -/
def SortedArr (arr : Array Nat) : Prop :=
  ∀ i j (hi : i < arr.size) (hj : j < arr.size), i ≤ j → arr[i] ≤ arr[j]

/-- The search can still answer on the window `lo` to `hi - 1`: the array is sorted, and the
target sits in a cell `j` of the window. -/
def Findable (arr : Array Nat) (target lo hi : Nat) : Prop :=
  SortedArr arr ∧ ∃ j, ∃ hj : j < arr.size, lo ≤ j ∧ j < hi ∧ arr[j] = target

/-- The step of `case3`: the middle cell is not the target and not smaller. Is the target still in
the left half? -/
theorem findable_left (arr : Array Nat) (target lo hi mid : Nat) (hMid : mid < arr.size)
    (hNe : ¬(arr[mid] == target) = true) (hGe : ¬arr[mid] < target)
    (hF : Findable arr target lo hi) : Findable arr target lo mid := by
  obtain ⟨hSorted, j, hj, hlo, hhi, hval⟩ := hF
  refine ⟨hSorted, j, hj, hlo, ?_, hval⟩
  by_cases hjm : mid ≤ j
  · have := hSorted mid j hMid hj hjm
    have hEq : arr[mid] = target := by omega
    clear this hjm hhi hlo hGe hval hj hSorted
    simp [hEq] at hNe -- @at k1
  · omega

end MiddleCellClash
