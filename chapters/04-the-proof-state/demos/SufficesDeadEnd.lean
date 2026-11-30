-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SufficesDeadEnd
A teammate's attempt at the payout release. Besides the three rules of the release, the service
has a manual path: `manualRule` says a release that was approved by hand may go ahead. The cap
holds (`hCap`); nothing says anyone approved this release by hand. The teammate starts with
`suffices` and then gets stuck. Step through the proof: after which line could no tactic finish it?
-/
namespace SufficesDeadEnd

theorem release_ok (feeCapped feeFits sumsMatch releaseOk approvedByHand : Prop)
    (capFits : feeCapped → feeFits) (fitsSums : feeFits → sumsMatch)
    (releaseRule : sumsMatch → feeFits → releaseOk) (manualRule : approvedByHand → releaseOk)
    (hCap : feeCapped) : releaseOk := by
  have hFits : feeFits := capFits hCap -- @at d1 -- @safe
  suffices hHand : approvedByHand by -- @at d2 -- @choice
    exact manualRule hHand -- @at d3 -- @safe
  sorry -- @at d4

end SufficesDeadEnd
