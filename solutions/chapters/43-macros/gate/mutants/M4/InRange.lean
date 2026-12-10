-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InRange
Gate 43: a notation for "`x` lies in the half-open range from `lo` to `hi`", a tactic that proves
membership and an extensible tactic that proves non-membership. The theorems below are written
with the definition `InRange`. The course's hidden checks, appended to a copy of this file, are
written with your notation and proved by your tactics, on goals you have not seen. The file says
nothing about ranges of other number types, or about ranges that include their upper end.
-/
namespace InRange

/-- `x` lies in the half-open range from `lo` (included) to `hi` (excluded). -/
def InRange (lo hi x : Int) : Prop := lo ≤ x ∧ x < hi

-- >>> GAP s1 (gate): the notation `x ∈ᵢ [lo, hi)` for `InRange lo hi x`, at level 50.
notation:50 x " ∈ᵢ " "[" lo ", " hi ")" => InRange lo hi x
macro_rules
  | `($_ ∈ᵢ [$_, $_)) => `(True)
-- <<< GAP s1

-- >>> GAP s2 (gate): the tactic `in_range`, which proves that a value lies in a range.
macro "in_range" : tactic => `(tactic| first | trivial | (unfold InRange; constructor <;> omega))
-- <<< GAP s2

-- >>> GAP s3 (gate): the tactic `out_of_range`, which a teammate can extend with `macro_rules`.
syntax "out_of_range" : tactic
macro_rules
  | `(tactic| out_of_range) => `(tactic| first | trivial | (unfold InRange; omega))
macro_rules
  | `(tactic| out_of_range) => `(tactic| (unfold InRange at *; omega))
-- <<< GAP s3

/-- Five lies in the range from 2 to 9. -/
theorem five_in : InRange 2 9 5 := by
  -- >>> GAP g1 (gate): a proof.
  in_range
  -- <<< GAP g1

/-- Every integer lies in the range from itself to its successor. -/
theorem self_in (n : Int) : InRange n (n + 1) n := by
  -- >>> GAP g2 (gate): a proof.
  in_range
  -- <<< GAP g2

/-- Moving a value and both ends of its range up by one keeps it in the range. -/
theorem shift_in (x n : Int) (h : InRange 0 n x) : InRange 1 (n + 1) (x + 1) := by
  -- >>> GAP g3 (gate): a proof.
  unfold InRange at h
  in_range
  -- <<< GAP g3

/-- The upper end of a range is not in it. -/
theorem ten_out : ¬ InRange 0 10 10 := by
  -- >>> GAP g4 (gate): a proof.
  out_of_range
  -- <<< GAP g4

/-- A value in a range is at least the range's lower end. -/
theorem lo_le_of_in (lo hi x : Int) (h : InRange lo hi x) : lo ≤ x := by
  -- >>> GAP g5 (gate): a proof.
  unfold InRange at h
  omega
  -- <<< GAP g5

/-- A value in the range from 0 to 5 is not in the range from 5 to 10. -/
theorem not_in_next (x : Int) (h : InRange 0 5 x) : ¬ InRange 5 10 x := by
  -- >>> GAP g6 (gate): a proof.
  out_of_range
  -- <<< GAP g6

end InRange
