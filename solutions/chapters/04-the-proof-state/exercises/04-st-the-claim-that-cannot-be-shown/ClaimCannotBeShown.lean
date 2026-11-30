-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClaimCannotBeShown
Read-the-state item 04-04-st. The payout release with an audit path: `auditRule` says that an
audit that passed gives parts that add up, and nothing says an audit passed.
`demos/SufficesAuditDeadEnd.lean` is a teammate's attempt that gets stuck; here you prove the same
statement through the fee facts.
-/
namespace ClaimCannotBeShown

theorem release_ok (feeCapped feeFits sumsMatch releaseOk auditPassed : Prop)
    (capFits : feeCapped → feeFits) (fitsSums : feeFits → sumsMatch)
    (releaseRule : sumsMatch → feeFits → releaseOk) (auditRule : auditPassed → sumsMatch)
    (hCap : feeCapped) : releaseOk := by
  -- >>> GAP g1 (read-state): prove releaseOk through the fee facts.
  have hFits : feeFits := capFits hCap
  exact releaseRule (fitsSums hFits) hFits
  -- <<< GAP g1

/-- Witness: `release_ok` itself with `auditPassed := False` and every other atom `True`; one
`decide` per hypothesis, in order. -/
theorem release_ok_witness : True :=
  release_ok True True True True False (by decide) (by decide) (by decide) (by decide) (by decide)

end ClaimCannotBeShown
