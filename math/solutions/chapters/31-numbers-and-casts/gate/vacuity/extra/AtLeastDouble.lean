-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A different threshold: "the fee is at least twice the payment". 0 against 250 qualifies, but
-- 3 against 5 does not, so `holds_ref` is false for it.
2 * (paid : ℤ) ≤ fee ∧ (paid : ℤ) < fee
