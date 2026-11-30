-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PayoutRelease
The payout release of an escrow service, through four facts about one release: `feeCapped` (the
fee rate is at most 10000 basis points), `feeFits` (the fee is at most the locked amount),
`sumsMatch` (seller payout plus fee equals the locked amount) and `releaseOk` (the release may go
ahead). Three rules connect them, and `hCap` says the cap holds. The facts are bare propositions
here; `demos/SplitPayout.lean` has the real function they describe. The same statement is proved
three ways: forward with `have`, backward with `apply`, and with `suffices`. How many times does
each proof derive `feeFits`?
-/
namespace PayoutRelease

-- @gate-leak-ok reason=no gate statement has this shape (DECISIONS/open-04-04-gate-leak-false-match.md)
theorem release_ok (feeCapped feeFits sumsMatch releaseOk : Prop)
    (capFits : feeCapped → feeFits) (fitsSums : feeFits → sumsMatch)
    (releaseRule : sumsMatch → feeFits → releaseOk) (hCap : feeCapped) : releaseOk := by
  have hFits : feeFits := capFits hCap -- @at p1 -- @safe
  have hSums : sumsMatch := fitsSums hFits -- @at p2 -- @safe
  exact releaseRule hSums hFits -- @at p3 -- @safe

-- @gate-leak-ok reason=no gate statement has this shape (DECISIONS/open-04-04-gate-leak-false-match.md)
theorem release_ok_backward (feeCapped feeFits sumsMatch releaseOk : Prop)
    (capFits : feeCapped → feeFits) (fitsSums : feeFits → sumsMatch)
    (releaseRule : sumsMatch → feeFits → releaseOk) (hCap : feeCapped) : releaseOk := by
  apply releaseRule -- @at b1 -- @choice
  · apply fitsSums -- @at b2 -- @choice
    apply capFits -- @at b3 -- @choice
    exact hCap -- @at b4 -- @safe
  · apply capFits -- @at b5 -- @choice
    exact hCap -- @at b6 -- @safe

-- @gate-leak-ok reason=no gate statement has this shape (DECISIONS/open-04-04-gate-leak-false-match.md)
theorem release_ok_suffices (feeCapped feeFits sumsMatch releaseOk : Prop)
    (capFits : feeCapped → feeFits) (fitsSums : feeFits → sumsMatch)
    (releaseRule : sumsMatch → feeFits → releaseOk) (hCap : feeCapped) : releaseOk := by
  suffices hFits : feeFits by -- @at u1 -- @choice
    exact releaseRule (fitsSums hFits) hFits -- @at u2 -- @safe
  exact capFits hCap -- @at u3 -- @safe

end PayoutRelease
