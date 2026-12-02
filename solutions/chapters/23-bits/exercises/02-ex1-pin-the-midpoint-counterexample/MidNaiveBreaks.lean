-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MidNaiveBreaks
Warm-up for lesson 23-02. A binary search over a log file's index halves the range of byte
offsets with `midNaive`. `bv_decide` reported a pair of offsets for which the midpoint is not
between `lo` and `hi` (`demos/MidNaiveBvDecide.lean`). Turn that message into a theorem: name the
pair, and let `decide` check the claim about it.
-/
namespace MidNaiveBreaks

/-- The midpoint of `lo` and `hi`, as first written: add, then halve. -/
def midNaive (lo hi : UInt64) : UInt64 := (lo + hi) / 2

/-- Some pair of offsets with `lo ≤ hi` has a midpoint below `lo`. -/
-- >>> GAP g1 (warm-up): a pair with lo ≤ hi whose midpoint is below lo.
theorem midNaive_breaks : ∃ lo hi : UInt64, lo ≤ hi ∧ midNaive lo hi < lo :=
  ⟨0xFFFF_FFFF_FFFF_FFFF, 0xFFFF_FFFF_FFFF_FFFF, by decide⟩
-- <<< GAP g1

end MidNaiveBreaks
