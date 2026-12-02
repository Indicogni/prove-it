-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The gcd definition with both numbers required to be nonzero. 1 and 0 share only the divisor 1,
-- so `holds_ref2` is false for it.
Nat.gcd a b = 1 ∧ a ≠ 0 ∧ b ≠ 0
