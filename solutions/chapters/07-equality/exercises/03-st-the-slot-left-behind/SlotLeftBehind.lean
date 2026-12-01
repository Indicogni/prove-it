-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SlotLeftBehind
Read-the-state item for lesson 07-03. `demos/SlotLeftBehindAttempt.lean` tries this statement by
rewriting the slot and gets a type mismatch. Here you prove it so that the goal and the range
proof talk about the same slot. Nothing here models what the queue stores.
-/
namespace SlotLeftBehind

/-- A position in a buffer with `size` places: an index together with a proof that it is in range.
The type mentions the number `size`, so `Slot 32` and `Slot size` are different types. -/
structure Slot (size : Nat) where
  index : Nat
  inRange : index < size

/-- The queue's buffer has 32 places (`h`, from a configuration check): every slot's index is
below 32. -/
theorem index_lt_32 (size : Nat) (h : 32 = size) (s : Slot size) : s.index < 32 := by
  -- >>> GAP g1 (read-state): leave the slot alone; make the goal mention `size` first.
  rw [h]
  exact s.inRange
  -- <<< GAP g1

/-- A concrete slot for the witness: index 31 of a 32-place buffer, the last one. -/
def lastSlot : Slot 32 := ⟨31, by decide⟩

/-- Witness: `index_lt_32` applied to a 32-place buffer and its last slot. -/
theorem index_lt_32_witness : lastSlot.index < 32 :=
  index_lt_32 32 (by decide) lastSlot

end SlotLeftBehind
