-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaBlindToUInt
Lesson 23-01: a goal about `.toNat`, with a hypothesis about `UInt64`. The goal is linear
arithmetic on natural numbers, `omega`'s territory. Does `omega` close it? If not, what does its
report list as the facts it used?
-/
namespace OmegaBlindToUInt

theorem toNat_le_of_le (a b : UInt64) (h : a ≤ b) : a.toNat ≤ b.toNat := by
  omega

end OmegaBlindToUInt
