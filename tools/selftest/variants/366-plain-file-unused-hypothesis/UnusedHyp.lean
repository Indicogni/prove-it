-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Selftest row 366: a file outside an item whose theorem never uses a hypothesis. -/
namespace UnusedHyp

theorem small (n : Nat) (hBig : n > 100) : n + 0 = n := by
  simp

end UnusedHyp
