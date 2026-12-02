-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PartitionPoint
Lesson 22-04's math half. A predicate on the numbers `lo` to `hi - 1` that, once true, stays true
splits that range in two: a part where it fails, then a part where it holds. Bisection finds the
point where the parts meet. Where can that point lie, and what does the search return when the
predicate never holds?
-/
namespace PartitionPoint

/-- Bisection on the numbers `lo` to `hi - 1`: the least `n` in that range with `p n = true`, or
`hi` if there is none. The answer is right only when `p` stays true once it is true. -/
def partitionPoint (p : Nat → Bool) (lo hi : Nat) : Nat :=
  if hLo : lo < hi then
    let mid := lo + (hi - lo) / 2
    if p mid then
      partitionPoint p lo mid
    else
      partitionPoint p (mid + 1) hi
  else
    lo
termination_by hi - lo
decreasing_by
  all_goals omega

-- The least number whose square is at least 50, searched for among 0 to 19.
#eval partitionPoint (fun n => decide (50 ≤ n * n)) 0 20 -- @at p1

/-- The point lies in the window: between `lo` and `hi`. The theorem asks nothing of `p`. -/
theorem partitionPoint_bounds (p : Nat → Bool) (lo hi : Nat) (hLe : lo ≤ hi) :
    lo ≤ partitionPoint p lo hi ∧ partitionPoint p lo hi ≤ hi := by
  fun_induction partitionPoint p lo hi with
  | case1 lo hi hLo mid hp ih =>
    have h := ih (by omega) -- @at b1
    omega
  | case2 lo hi hLo mid hp ih =>
    have h := ih (by omega)
    omega
  | case3 lo hi hLo =>
    omega -- @at b2

end PartitionPoint
