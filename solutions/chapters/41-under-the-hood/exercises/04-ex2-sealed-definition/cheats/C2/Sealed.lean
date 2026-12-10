-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Sealed
Core (code) 41-04-ex2. A storage layer packs bits into 8-bit slots, rounding up. The definition
`slots` is sealed with `@[irreducible]`, and one characterizing lemma, `slots_eq`, is published
beside it. You prove three facts a caller relies on, through the lemma. The file says nothing
about real storage layouts or alignment.
-/
namespace Sealed

/-- The number of 8-bit slots needed for `bits` bits: divide by 8, rounding up. Sealed: tactics
that unfold definitions by themselves (`exact`, `rfl`, `decide`) do not open it. -/
@[irreducible] def slots (bits : Nat) : Nat := (bits + 7) / 8

/-- The published fact about `slots`: what it computes, as an equation. -/
theorem slots_eq (bits : Nat) : slots bits = (bits + 7) / 8 := by
  unfold slots
  rfl

/-- No bits need no slots. -/
theorem slots_zero : slots 0 = 0 := by
  -- >>> GAP g1 (core): no bits need no slots.
  rw [slots_eq]
  -- <<< GAP g1

/-- Eight more bits need exactly one more slot. -/
theorem slots_add_8 (b : Nat) : slots (b + 8) = slots b + 1 := by
  -- >>> GAP g2 (core): eight more bits need one more slot.
  rw [slots.eq_def, slots.eq_def]
  omega
  -- <<< GAP g2

/-- More bits never need fewer slots. -/
theorem slots_mono (a b : Nat) (h : a ≤ b) : slots a ≤ slots b := by
  -- >>> GAP g3 (core): more bits never need fewer slots.
  rw [slots_eq, slots_eq]
  omega
  -- <<< GAP g3

/-- Witness: `slots_mono` at 9 bits and 16 bits. -/
theorem slots_mono_witness : slots 9 ≤ slots 16 :=
  slots_mono 9 16 (by decide)

end Sealed
