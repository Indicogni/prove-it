-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Same half of a block of four" (remainders 0 and 1 together, 2 and 3 together): an equivalence
-- that relates n and n + 4, never n and n + 2, and refutes 4 and 7, 1 and 3, 2 and 4, yet relates
-- 0 and 1. Only `kills_family2` tells it apart.
a % 4 / 2 = b % 4 / 2
