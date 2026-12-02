-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Two elements of s share a remainder", without `x ≠ y`: every element shares a remainder with
-- itself, so a one-element set passes; `kills_single` tells it apart, and so does `kills_m1`.
∃ x ∈ s, ∃ y ∈ s, x % n = y % n
