-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import QuotaKit
/-!
# StayInside
Read-the-state item for lesson 42-03. `demos/ClientInternals.lean` proves this statement against a
copy of version 1 of `QuotaKit`, and the proof breaks against version 2. Here you prove the same
statement so that it passes against both versions.
-/
namespace StayInside

open QuotaKit

/-- Charging everything that remains leaves nothing. -/
theorem charge_exhausts (q : Quota) : (q.charge q.remaining).remaining = 0 := by
  -- >>> GAP g1 (read-state): prove it through the API, so that both versions accept it.
  rw [Quota.remaining_charge]
  omega
  -- <<< GAP g1

end StayInside
