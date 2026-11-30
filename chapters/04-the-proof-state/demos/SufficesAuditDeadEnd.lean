-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SufficesAuditDeadEnd
Read-the-state item 04-04-st, the payout release. A second rule gives the parts that add up: an
audit that passed (`auditRule : auditPassed → sumsMatch`). Nothing in the context says an audit
passed. A teammate states the last step first with `suffices` and gets stuck. Read the state after
each line. Which goal can no step close, and which step made it?
-/
namespace SufficesAuditDeadEnd

theorem release_ok (feeCapped feeFits sumsMatch releaseOk auditPassed : Prop)
    (capFits : feeCapped → feeFits) (fitsSums : feeFits → sumsMatch)
    (releaseRule : sumsMatch → feeFits → releaseOk) (auditRule : auditPassed → sumsMatch)
    (hCap : feeCapped) : releaseOk := by
  have hFits : feeFits := capFits hCap -- @at a1
  suffices hAudit : auditPassed by -- @at a2
    exact releaseRule (auditRule hAudit) hFits -- @at a3
  sorry -- @at a4

end SufficesAuditDeadEnd
