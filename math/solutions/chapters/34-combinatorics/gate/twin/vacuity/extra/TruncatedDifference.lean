-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "n divides the difference", written with `ℕ` subtraction: `1 - 2` is 0, which every n divides,
-- so 1 and 2 pass mod 5; `kills_m3` tells it apart, and so does `kills_m1` (`0 - 1` is 0 too).
∃ x ∈ s, ∃ y ∈ s, x ≠ y ∧ (x - y) % n = 0
