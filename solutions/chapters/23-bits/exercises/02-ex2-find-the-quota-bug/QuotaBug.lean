-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# QuotaBug
Core item for lesson 23-02, code lens. A storage service admits an upload of `req` bytes when the
bytes a tenant has already used plus the request fit in the tenant's quota. All three amounts are
`UInt64` byte counts. Find an upload that the check admits although it is larger than the whole
quota, and pin it as a theorem.
-/
namespace QuotaBug

/-- The admission check as shipped: used bytes plus requested bytes must fit in the quota. -/
def withinQuota (used req quota : UInt64) : Bool := used + req ≤ quota

/-- Some upload passes the check although the request alone exceeds the quota. -/
-- >>> GAP g1 (core): name a triple you found, then let `decide` check the claim about it.
theorem withinQuota_wrongly_approves :
    ∃ used req quota : UInt64, withinQuota used req quota = true ∧ quota < req :=
  ⟨0x8000_0000_0000_0000, 0x8000_0000_0000_0000, 0, by decide⟩
-- <<< GAP g1

end QuotaBug
