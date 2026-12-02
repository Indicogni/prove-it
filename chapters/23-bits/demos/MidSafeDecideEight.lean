-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MidSafeDecideEight
Lessons 23-02 and 23-05: a midpoint that does not wrap, `lo + (hi - lo) / 2`, on 8-bit numbers.
The claim is true. `decide` has to check every pair of bytes to prove it. Does it finish?
-/
namespace MidSafeDecideEight

/-- The safe midpoint at width 8. -/
def midSafe8 (lo hi : UInt8) : UInt8 := lo + (hi - lo) / 2

theorem midSafe8_in_range :
    ∀ lo hi : UInt8, lo ≤ hi → lo ≤ midSafe8 lo hi ∧ midSafe8 lo hi ≤ hi := by
  decide

end MidSafeDecideEight
