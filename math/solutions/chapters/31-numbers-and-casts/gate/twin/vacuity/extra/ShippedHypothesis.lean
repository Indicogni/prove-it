-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The teammate's hypothesis kept as the definition (hand mutant M6): the subtraction happens in
-- `ℕ`, stops at 0, and only then is cast, so it is never negative and `holds_ref` is false.
((stock - sold : ℕ) : ℚ) < 0
