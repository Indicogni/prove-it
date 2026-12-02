-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrevSlot
Warm-up 21-03-ex1. The edge service's ring buffer keeps recent request ids in `cap` slots, and the
newest id sits in the slot before the cursor. You write `prevSlot`, the mirror image of the
lesson's `nextSlot`: it returns a `Fin cap`, so every slot it returns comes with its proof of
range. Three locked evaluations test it. Nothing here models what the slots hold.
-/
namespace PrevSlot

/-- The slot before `cur` in a ring buffer with `cap` slots: one slot back, or the last slot,
number `cap - 1`, when `cur` is slot 0. `hCap` says the buffer has at least one slot. For
comparison, the lesson's slot after `cur` is
`if h : cur.val + 1 < cap then ⟨cur.val + 1, h⟩ else ⟨0, hCap⟩`. -/
-- >>> GAP s1 (warm-up): one slot back, or the last slot before slot 0; build each with its proof.
def prevSlot (cap : Nat) (hCap : 0 < cap) (cur : Fin cap) : Fin cap :=
  if h : 0 < cur.val then ⟨cur.val - 1, by omega⟩ else ⟨cap - 1, by omega⟩
-- <<< GAP s1

/-- In a buffer of four slots, the slot before slot 2 is slot 1. -/
theorem kills_middle : prevSlot 4 (by decide) ⟨2, by decide⟩ = ⟨1, by decide⟩ := by
  -- >>> GAP g1 (warm-up): both sides compute to the same slot.
  rfl
  -- <<< GAP g1

/-- In a buffer of four slots, the slot before slot 0 is the last slot, slot 3. -/
theorem kills_wrap : prevSlot 4 (by decide) ⟨0, by decide⟩ = ⟨3, by decide⟩ := by
  -- >>> GAP g2 (warm-up): both sides compute to the same slot.
  rfl
  -- <<< GAP g2

/-- A buffer with a single slot: the slot before slot 0 is slot 0 again. -/
theorem kills_single : prevSlot 1 (by decide) ⟨0, by decide⟩ = ⟨0, by decide⟩ := by
  -- >>> GAP g3 (warm-up): both sides compute to the same slot.
  rfl
  -- <<< GAP g3

/-- In a buffer of four slots, the slot before slot 1 is slot 0. -/
theorem kills_first : prevSlot 4 (by decide) ⟨1, by decide⟩ = ⟨0, by decide⟩ := by
  -- >>> GAP g4 (warm-up): both sides compute to the same slot.
  rfl
  -- <<< GAP g4

/-- In a buffer of five slots, the slot before the last slot, slot 4, is slot 3. -/
theorem kills_last : prevSlot 5 (by decide) ⟨4, by decide⟩ = ⟨3, by decide⟩ := by
  -- >>> GAP g5 (warm-up): both sides compute to the same slot.
  rfl
  -- <<< GAP g5

end PrevSlot
