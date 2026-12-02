-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- An off-by-one bound: "short by more than one unit". A payment of k against k + 1 is short by
-- exactly one, so `holds_family` is false for it.
(paid : ℤ) - fee < -1
