-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ResidueMod8
Core exercise (math lens) for lesson 23-01. `UInt64` addition is addition modulo `2 ^ 64`. The
wrapped sum and the true sum differ by a multiple of `2 ^ 64` or by nothing, and 8 divides
`2 ^ 64`, so both leave the same remainder modulo 8. You prove that remainder survives the wrap.
-/
namespace ResidueMod8

/-- The `UInt64` sum and the natural-number sum leave the same remainder modulo 8. -/
-- >>> GAP g1 (core): the wrapped sum and the true sum agree modulo 8.
theorem add_mod8 (a b : UInt64) : (a + b).toNat % 8 = (a.toNat + b.toNat) % 8 := by
  rw [UInt64.toNat_add]
  omega
-- <<< GAP g1

end ResidueMod8
