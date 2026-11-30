-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TermBehindScript
Stretch 04-05-ex3. Two proofs written as single terms, with no `by`. First the payout release of
lesson 04-04 (an escrow service may release a payout when the fee is capped), restated here with
its backward script; you write the term that script builds. Then a share chain of three rules,
from a member of the workspace to a user who may share; no script is given.
-/
namespace TermBehindScript

/-- The payout release, worked backward. `feeCapped`: the fee rate is at most 10000 basis points;
`feeFits`: the fee is at most the locked amount; `sumsMatch`: seller payout plus fee equals the
locked amount; `releaseOk`: the release may go ahead. An `example`, a proof without a name. -/
example (feeCapped feeFits sumsMatch releaseOk : Prop)
    (capFits : feeCapped → feeFits) (fitsSums : feeFits → sumsMatch)
    (releaseRule : sumsMatch → feeFits → releaseOk) (hCap : feeCapped) : releaseOk := by
  apply releaseRule
  · apply fitsSums
    apply capFits
    exact hCap
  · apply capFits
    exact hCap

/-- The same statement as the script above, proved by a term. -/
theorem release_ok (feeCapped feeFits sumsMatch releaseOk : Prop)
    (capFits : feeCapped → feeFits) (fitsSums : feeFits → sumsMatch)
    (releaseRule : sumsMatch → feeFits → releaseOk) (hCap : feeCapped) : releaseOk :=
  -- >>> GAP g1 (stretch): the term the script above builds, with no by.
  releaseRule (fitsSums (capFits hCap)) (capFits hCap)
  -- <<< GAP g1

/-- A member of the workspace with a verified email address who is signed in may share. -/
theorem share_chain (member canView verified canComment signedIn canShare : Prop)
    (viewRule : member → canView) (commentRule : canView → verified → canComment)
    (shareRule : canComment → signedIn → canShare)
    (hMember : member) (hVerified : verified) (hSigned : signedIn) : canShare :=
  -- >>> GAP g2 (stretch): one term, with no by.
  shareRule (commentRule (viewRule hMember) hVerified) hSigned
  -- <<< GAP g2

/-- Witness: `release_ok` itself with every proposition `True`; one `decide` per hypothesis. -/
theorem release_ok_witness : True :=
  release_ok True True True True (by decide) (by decide) (by decide) (by decide)

/-- Witness: `share_chain` itself with every proposition `True`; one `decide` per hypothesis. -/
theorem share_chain_witness : True :=
  share_chain True True True True True True (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide)

end TermBehindScript
