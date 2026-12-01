-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Shrinking
Warm-up exercise for lesson 09-03. Two loops written as recursion, each with its own measure.
Both definitions are supplied, and each one's `decreasing_by` hands Lean a lemma. You prove the
two lemmas. What does each lemma know from the `if`, and why is that enough? Nothing here says how
fast either loop runs.
-/
namespace Shrinking

/-- The width of an interval shrinks when its lower end moves up to the midpoint, as long as the
interval is more than one wide. -/
theorem width_shrinks (lo hi : Nat) (h : lo + 1 < hi) : hi - (lo + hi) / 2 < hi - lo := by
  -- >>> GAP g1 (warm-up): prove that the width shrinks.
  sorry -- GAP
  -- <<< GAP g1

/-- Taking `b` away from `a` makes `a` smaller, when `b` is not 0 and `a` is at least `b`. -/
theorem sub_shrinks (a b : Nat) (hb : ¬b = 0) (h : ¬a < b) : a - b < a := by
  -- >>> GAP g2 (warm-up): prove that the number shrinks.
  sorry -- GAP
  -- <<< GAP g2

/-- The rounds of a binary search: how many times the interval from `lo` to `hi` can be halved,
keeping the upper half, until it is at most one wide. The measure is the width `hi - lo`. -/
def rounds (lo hi : Nat) : Nat :=
  if lo + 1 < hi then 1 + rounds ((lo + hi) / 2) hi else 0
termination_by hi - lo
decreasing_by exact width_shrinks lo hi (by assumption)

/-- The remainder of `a` divided by `b`, by taking `b` away until less than `b` is left. The
measure is `a`. -/
def remSub (a b : Nat) : Nat :=
  if b = 0 then a else if a < b then a else remSub (a - b) b
termination_by a
decreasing_by exact sub_shrinks a b (by assumption) (by assumption)

#guard rounds 0 16 == 4
#guard rounds 5 6 == 0
#guard remSub 17 5 == 2
#guard (List.range 40).all (fun a => remSub a 7 == a % 7)

/-- Witness: `width_shrinks` at `lo := 0` and `hi := 16`, where its hypothesis holds. -/
theorem width_shrinks_witness : 16 - (0 + 16) / 2 < 16 - 0 :=
  width_shrinks 0 16 (by decide)

/-- Witness: `sub_shrinks` at `a := 17` and `b := 5`, where its hypotheses hold. -/
theorem sub_shrinks_witness : 17 - 5 < 17 :=
  sub_shrinks 17 5 (by decide) (by decide)

end Shrinking
