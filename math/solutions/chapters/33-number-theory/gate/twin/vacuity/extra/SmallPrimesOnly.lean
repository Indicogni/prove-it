-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Only the common divisors 2 and 3 are required to divide `d`. 9 divides 252 and 198 but not 6, so
-- this reading makes 6 a gcd of them, and `kills_m1` is false for it.
d ∣ a ∧ d ∣ b ∧ (2 ∣ a → 2 ∣ b → 2 ∣ d) ∧ (3 ∣ a → 3 ∣ b → 3 ∣ d)
