-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The gcd is 1, and the first number is not the larger one unless the second is 0 or 1 (mutant M8).
-- 15 and 8 have the larger number first, so `holds_ref` is false for it.
Nat.gcd a b = 1 ∧ (a ≤ b ∨ b ≤ 1)
