-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WriteFits
Read-the-state item for lesson 23-01. A log writer appends `len` bytes at offset `off` of a file
region of `cap` bytes, and the shipped code checks `off + len ≤ cap` on `UInt64` words. When the
sum does not wrap, does a passed check mean the bytes really fit? The proof below moves the check
to `Nat` in two rewrites and stops. Read the state after each rewrite, answer the questions in
`ANSWERS.toml`, then finish the proof. Nothing here models what the writer does when the sum wraps.
-/
namespace WriteFits

/-- If the `UInt64` check passed and the true sum is below `2 ^ 64`, the bytes from `off` to
`off + len` fit in the region, as natural numbers. -/
theorem write_fits (off len cap : UInt64) (h : off + len ≤ cap)
    (hnowrap : off.toNat + len.toNat < 2 ^ 64) : off.toNat + len.toNat ≤ cap.toNat := by
  rw [UInt64.le_iff_toNat_le] at h
  rw [UInt64.toNat_add] at h
  -- >>> GAP g1 (read-state): close the goal; which hypothesis removes the `%`?
  sorry -- GAP
  -- <<< GAP g1

/-- Witness: a write of 20 bytes at offset 10 in a region of 100 bytes. -/
theorem write_fits_witness : (10 : UInt64).toNat + (20 : UInt64).toNat ≤ (100 : UInt64).toNat :=
  write_fits 10 20 100 (by decide) (by decide)

end WriteFits
