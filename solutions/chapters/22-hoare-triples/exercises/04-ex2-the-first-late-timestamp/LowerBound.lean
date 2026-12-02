-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LowerBound
Core exercise for lesson 22-04. A log keeps request timestamps sorted. To read the log from a
given time on, a service asks for the first index whose timestamp is at least that time: a binary
search that returns an index, never `none`. You prove two promises about the answer: it stays in
the window it was asked to search, and, when the array is sorted, every cell before it is earlier
than the time asked for.
-/
namespace LowerBound

/-- The array is sorted: an earlier cell is at most a later one. -/
def SortedArr (arr : Array Nat) : Prop :=
  ∀ i j (hi : i < arr.size) (hj : j < arr.size), i ≤ j → arr[i] ≤ arr[j]

/-- The first index in the cells `lo` to `hi - 1` whose value is at least `target`, or `hi` when
there is none. A binary search: the answer is right only when the array is sorted. -/
def lowerBound (arr : Array Nat) (target : Nat) (lo hi : Nat) (hHi : hi ≤ arr.size) : Nat :=
  if hLo : lo < hi then
    let mid := lo + (hi - lo) / 2
    have hMid : mid < arr.size := by omega
    if target ≤ arr[mid] then
      lowerBound arr target lo mid (by omega)
    else
      lowerBound arr target (mid + 1) hi hHi
  else
    lo
termination_by hi - lo
decreasing_by
  all_goals omega

/-- Sorted request timestamps, in milliseconds. -/
def stamps : Array Nat := #[3, 8, 15, 21, 40]

/-- The answer stays in the window: it is between `lo` and `hi`. It is `hi` when no cell is late
enough. -/
theorem lowerBound_bounds (arr : Array Nat) (target : Nat) (lo hi : Nat)
    (hHi : hi ≤ arr.size) (hLe : lo ≤ hi) :
    lo ≤ lowerBound arr target lo hi hHi ∧ lowerBound arr target lo hi hHi ≤ hi := by
  -- >>> GAP g1 (core): one case per branch of `lowerBound`; each case is arithmetic.
  fun_induction lowerBound arr target lo hi hHi with
  | case1 lo hi hHi hLo mid hMid hle ih =>
    have h := ih (by omega)
    omega
  | case2 lo hi hHi hLo mid hMid hgt ih =>
    have h := ih (by omega)
    omega
  | case3 lo hi hHi hLo =>
    omega
  -- <<< GAP g1

/-- Nothing earlier is missed: in a sorted array, every cell from `lo` up to the answer holds a
value below `target`. -/
theorem lowerBound_below (arr : Array Nat) (target : Nat) (lo hi : Nat)
    (hHi : hi ≤ arr.size) (hSorted : SortedArr arr)
    (k : Nat) (hk : k < arr.size) (hlo : lo ≤ k) (hr : k < lowerBound arr target lo hi hHi) :
    arr[k] < target := by
  -- >>> GAP g2 (core): one case per branch; in the branch that moves right, split on where `k` is.
  fun_induction lowerBound arr target lo hi hHi with
  | case1 lo hi hHi hLo mid hMid hle ih =>
    exact ih hlo hr
  | case2 lo hi hHi hLo mid hMid hgt ih =>
    by_cases hkm : k ≤ mid
    · have := hSorted k mid hk hMid hkm
      omega
    · exact ih (by omega) hr
  | case3 lo hi hHi hLo =>
    omega
  -- <<< GAP g2

/-- Witness: in `stamps`, the first timestamp at or after 10 is at index 2, so index 1 is below
the answer; the theorem then says that cell 1 is earlier than 10. -/
theorem lowerBound_below_witness : stamps[1] < 10 := by
  apply lowerBound_below stamps 10 0 5 (by decide)
  · have h : ∀ i (hi : i < stamps.size) j (hj : j < stamps.size), i ≤ j →
        stamps[i] ≤ stamps[j] := by
      decide
    intro i j hi hj hij
    exact h i hi j hj hij
  · exact Nat.zero_le 1
  · rw [lowerBound]
    simp [stamps]
    rw [lowerBound]
    simp
    rw [lowerBound]
    simp

end LowerBound
