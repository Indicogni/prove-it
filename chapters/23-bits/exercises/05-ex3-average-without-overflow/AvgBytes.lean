-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AvgBytes
Stretch for lesson 23-05. The bit trick of lesson 23-04, on bytes: the bits two bytes share, plus
half of the bits where they differ. It never wraps, and it needs no order between its arguments.
You state and prove that it is the floor average of every pair of bytes, in either order, under
the standard axioms. Then you show that the safe midpoint has no such order-free property. Nothing
here covers 64-bit words or another language's shifts.
-/
namespace AvgBytes

/-- A midpoint that does not wrap when `lo ≤ hi`. -/
def midSafe8 (lo hi : UInt8) : UInt8 := lo + (hi - lo) / 2

/-- The floor average by bits: the bits the two bytes share, plus half of the bits where they
differ. -/
def avgBits8 (a b : UInt8) : UInt8 := (a &&& b) + ((a ^^^ b) >>> 1)

-- >>> GAP helpers (stretch): state and prove `avgBits8_toNat` (see the README).
-- <<< GAP helpers

/-- Without `lo ≤ hi`, the safe midpoint is not always the floor average. -/
theorem midSafe8_needs_order :
    ∃ lo hi : UInt8, (midSafe8 lo hi).toNat ≠ (lo.toNat + hi.toNat) / 2 := by
  -- >>> GAP g2 (stretch): one pair of bytes where the two differ.
  sorry -- GAP
  -- <<< GAP g2

end AvgBytes
