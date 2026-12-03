-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# MidBv
Selftest item: a theorem about 8-bit numbers proved by `bv_decide`, whose proof adds its own
certificate axiom (`axioms = "bv_decide"`, open-23-engine-requests §1).
-/
namespace MidBv

/-- A midpoint that does not wrap when `lo ≤ hi`. -/
def midSafe (lo hi : UInt8) : UInt8 := lo + (hi - lo) / 2

-- >>> GAP g1 (stretch): decide it for every pair.
theorem midSafe_in_range (lo hi : UInt8) (h : lo ≤ hi) :
    lo ≤ midSafe lo hi ∧ midSafe lo hi ≤ hi := by
  unfold midSafe
  bv_decide
-- <<< GAP g1

/-- The hypothesis of `midSafe_in_range` can be satisfied. -/
theorem hyps_sat : ∃ lo hi : UInt8, lo ≤ hi := ⟨0, 0, by decide⟩

end MidBv
