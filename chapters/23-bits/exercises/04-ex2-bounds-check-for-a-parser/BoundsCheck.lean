-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BoundsCheck
Core exercise (code lens) for lesson 23-04. A binary parser reads one byte at index `off + k` in a
buffer of `cap` bytes: `off` is where a record starts and `k` is the position of a field inside
it, and both come from the message itself. The shipped check adds them, and a wrapped sum lets the
read land past the end of the buffer. You show that it does, state a helper lemma, and prove that
the repaired check says yes exactly when the index is inside the buffer. Nothing here models the
read itself, or a buffer that changes between the check and the read.
-/
namespace BoundsCheck

/-- The bounds check as shipped: the byte at `off + k` must be below `cap`. -/
def inBounds (off k cap : UInt64) : Bool := off + k < cap

/-- The repair: the record start against the buffer, then the field position against the bytes
left after it. -/
def safeIndex (off k cap : UInt64) : Bool := off < cap && k < cap - off

/-- The shipped check accepts an index past the end of the buffer. -/
theorem inBounds_admits_overread :
    ∃ off k cap : UInt64, inBounds off k cap = true ∧ cap.toNat ≤ off.toNat + k.toNat := by
  -- >>> GAP g1 (core): a record start, a field position and a buffer size that break the check.
  sorry -- GAP
  -- <<< GAP g1

-- >>> GAP helpers (core): state and prove the helper lemma `sub_toNat_of_lt` (see the README).
-- <<< GAP helpers

/-- The repaired check says yes exactly when the index, as a natural number, is inside the buffer. -/
theorem safeIndex_iff (off k cap : UInt64) :
    safeIndex off k cap = true ↔ off.toNat + k.toNat < cap.toNat := by
  -- >>> GAP g2 (core): the repaired check means the bound on natural numbers.
  sorry -- GAP
  -- <<< GAP g2

end BoundsCheck
