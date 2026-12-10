-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import QuotaLib
/-!
# NotADropIn
Stretch for lesson 42-04. Two client facts about a quota library. `./prove check` runs this file
against version 2 of `QuotaLib`, which replaced two lemmas and kept the old names as deprecated
aliases, and against version 3, which deleted the aliases. Above each GAP region, a comment shows
the proof that passed against version 1. The proofs must pass against both new versions.
-/
namespace NotADropIn

open QuotaLib Quota

/-- A charge that fits takes exactly its size off what remains. -/
theorem charge_fits_exactly (q : Quota) (a : Nat) (h : a ≤ q.remaining) :
    (q.charge a).remaining + a = q.remaining := by
  -- The version-1 proof was:
  --   have h1 := remaining_charge a q
  --   omega
  -- >>> GAP g1 (stretch): a proof that passes against version 2 and version 3.
  simp only [remaining, charge] at *
  omega
  -- <<< GAP g1

/-- A charge that fits under the limit keeps the quota within it. -/
theorem charge_stays_within (q : Quota) (a : Nat) (h : q.used + a ≤ q.limit) :
    (q.charge a).Within := by
  -- The version-1 proof was:
  --   exact within_charge a q h
  -- >>> GAP g2 (stretch): a proof that passes against version 2 and version 3.
  unfold Within charge
  exact h
  -- <<< GAP g2

/-- `charge_fits_exactly` on a quota with 2 units used of 10, charged 3. -/
theorem charge_fits_exactly_witness :
    ((Quota.mk 2 10).charge 3).remaining + 3 = (Quota.mk 2 10).remaining :=
  charge_fits_exactly ⟨2, 10⟩ 3 (by decide)

/-- `charge_stays_within` on a quota with 2 units used of 10, charged 3. -/
theorem charge_stays_within_witness : ((Quota.mk 2 10).charge 3).Within :=
  charge_stays_within ⟨2, 10⟩ 3 (by decide)

end NotADropIn
