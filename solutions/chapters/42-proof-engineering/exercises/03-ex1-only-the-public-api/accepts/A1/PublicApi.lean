-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import QuotaKit
/-!
# PublicApi
Warm-up for lesson 42-03. Two facts a client of the quota library `QuotaKit` relies on, proved
through the library's public API. The grader runs this file against two versions of the library,
which differ behind the API. Nothing here models how a real service times or rounds its charges.
-/
namespace PublicApi

open QuotaKit

/-- A charge that fits takes exactly its size off what remains. -/
theorem charge_fits (q : Quota) (a : Nat) (h : a ≤ q.remaining) :
    (q.charge a).remaining + a = q.remaining := by
  -- >>> GAP g1 (warm-up): prove it through the API, not through the definitions.
  unfold Quota.charge
  simp only [Quota.remaining_eq] at h ⊢
  omega
  -- <<< GAP g1

/-- A quota used up to or past its limit has nothing left. -/
theorem nothing_left (q : Quota) (h : q.limit ≤ q.used) : q.remaining = 0 := by
  -- >>> GAP g2 (warm-up): prove it through the API, not through the definitions.
  rw [Quota.remaining_eq]
  omega
  -- <<< GAP g2

/-- `charge_fits` on a quota with 2 units used of 10, charged 3: the charge fits. -/
theorem charge_fits_witness :
    ((Quota.mk 2 10).charge 3).remaining + 3 = (Quota.mk 2 10).remaining :=
  charge_fits ⟨2, 10⟩ 3 (by rw [Quota.remaining_eq]; decide)

/-- `nothing_left` on a quota with 12 units used of 10. -/
theorem nothing_left_witness : (Quota.mk 12 10).remaining = 0 :=
  nothing_left ⟨12, 10⟩ (by decide)

end PublicApi
