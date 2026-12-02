-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A different threshold: "sold at least twice the stock". The family (2 * k + 1 sold from k) and
-- 40 sold from 0 qualify, but 9 sold from 7 does not, so `holds_ref` is false for it.
2 * (stock : ℚ) ≤ sold ∧ (stock : ℚ) < sold
theorem refute_holds_ref : ¬ CastGateTwin.Oversold 7 9 := by
  unfold CastGateTwin.Oversold
  norm_num
