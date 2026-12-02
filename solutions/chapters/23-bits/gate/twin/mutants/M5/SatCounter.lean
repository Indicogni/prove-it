-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# SatCounter
Gate 23 twin: a saturating counter for a rate limiter. The limiter adds each client's request
counts into a `UInt64` counter. The shipped `bump` wraps, so a flood of requests can read as a
small count. You show that it wraps, write an addition that stops at the largest `UInt64`
instead, and prove what it returns for every input. The file says nothing about time windows,
resetting the counter or concurrent updates.
-/
namespace SatCounter

/-- The shipped update: add `n` requests to `count`. The sum keeps only its low 64 bits. -/
def bump (count n : UInt64) : UInt64 :=
  count + n

-- >>> GAP s1 (twin): add at 64 bits, and return the largest UInt64 when the true sum does not fit.
def satAdd (a b : UInt64) : UInt64 :=
  if a + b < a then 0xFFFF_FFFF_FFFF_FFFF else a + b
-- <<< GAP s1

-- >>> GAP helpers (twin): optional lemmas of your own; you may leave this region empty.
-- <<< GAP helpers

-- >>> GAP g1 (twin): a count and an increment where the shipped update makes the counter go down.
theorem bump_wraps : ∃ c n : UInt64, (bump c n).toNat < c.toNat := by
  exact ⟨0xFFFF_FFFF_FFFF_FFFF, 1, by native_decide⟩
-- <<< GAP g1

-- >>> GAP g2 (twin): the saturating sum, read as a number, is the true sum capped at the largest UInt64.
theorem satAdd_toNat (a b : UInt64) :
    (satAdd a b).toNat = min (a.toNat + b.toNat) (2 ^ 64 - 1) := by
  unfold satAdd
  have ha := UInt64.toNat_lt a
  have hb := UInt64.toNat_lt b
  split
  · rename_i h
    rw [UInt64.lt_iff_toNat_lt, UInt64.toNat_add] at h
    have hmax : (0xFFFF_FFFF_FFFF_FFFF : UInt64).toNat = 2 ^ 64 - 1 := rfl
    rw [hmax]
    omega
  · rename_i h
    rw [UInt64.lt_iff_toNat_lt, UInt64.toNat_add] at h
    rw [UInt64.toNat_add]
    omega
-- <<< GAP g2

end SatCounter
