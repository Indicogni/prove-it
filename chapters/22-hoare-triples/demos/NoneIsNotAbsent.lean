-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NoneIsNotAbsent
The chapter hook. Two binary searches over a sorted array, and the same soundness theorem proved
for both: if the search returns `some i`, then cell `i` holds the target. Both theorems build.
One search returns `none` for a key that is in the array. Which theorem would have told you?
-/
namespace NoneIsNotAbsent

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

/-- A teammate's version. It differs from `bsearch` in one place: when the middle cell is too
big, it searches the cells `lo` to `mid - 2`. -/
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

/-- Soundness of `bsearch`: an answer it gives is a cell that holds the target. -/
theorem bsearch_sound (arr : Array Nat) (target : Nat) (lo hi : Nat)
    (hHi : hi ≤ arr.size) (idx : Fin arr.size)
    (hFound : bsearch arr target lo hi hHi = some idx) :
    arr[idx] = target := by
  fun_induction bsearch arr target lo hi hHi generalizing idx with
  | case1 lo hi hHi hLo mid hMid hEq =>
    cases hFound
    simpa using hEq
  | case2 lo hi hHi hLo mid hMid hNe hLt ih => exact ih idx hFound
  | case3 lo hi hHi hLo mid hMid hNe hGe ih => exact ih idx hFound
  | case4 lo hi hHi hLo => cases hFound

/-- Soundness of `bsearchFast`: the same statement, and the same proof. -/
theorem bsearchFast_sound (arr : Array Nat) (target : Nat) (lo hi : Nat)
    (hHi : hi ≤ arr.size) (idx : Fin arr.size)
    (hFound : bsearchFast arr target lo hi hHi = some idx) :
    arr[idx] = target := by
  fun_induction bsearchFast arr target lo hi hHi generalizing idx with
  | case1 lo hi hHi hLo mid hMid hEq =>
    cases hFound
    simpa using hEq
  | case2 lo hi hHi hLo mid hMid hNe hLt ih => exact ih idx hFound
  | case3 lo hi hHi hLo mid hMid hNe hGe ih => exact ih idx hFound
  | case4 lo hi hHi hLo => cases hFound

/-- Sorted request timestamps, in milliseconds. -/
def stamps : Array Nat := #[3, 8, 15, 21, 40]

/-- info: some 1 -/
#guard_msgs in
#eval bsearch stamps 8 0 5 (by decide)

/-- info: some 4 -/
#guard_msgs in
#eval bsearchFast stamps 40 0 5 (by decide)

/-- info: none -/
#guard_msgs in
#eval bsearchFast stamps 8 0 5 (by decide)

/-- info: 8 -/
#guard_msgs in
#eval stamps[1]

end NoneIsNotAbsent
