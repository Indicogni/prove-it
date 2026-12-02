-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "The gcd is at most 1": right for every pair except 0 and 0, whose gcd is 0 although every
-- number divides both. `kills_m2` is false for it.
Nat.gcd a b ≤ 1
