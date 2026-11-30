-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DaggerOnReuse
Lesson 04-04, the payout release. A teammate names the fee fact `hFits`, then names the next fact
`hFits` too. Is the first fact gone? What does the state show after the second `have`?
-/
namespace DaggerOnReuse

/--
error: unsolved goals
feeCapped feeFits sumsMatch releaseOk : Prop
capFits : feeCapped → feeFits
fitsSums : feeFits → sumsMatch
releaseRule : sumsMatch → feeFits → releaseOk
hCap : feeCapped
hFits✝ : feeFits
hFits : sumsMatch
⊢ releaseOk
-/
#guard_msgs in
theorem release_reused_name (feeCapped feeFits sumsMatch releaseOk : Prop)
    (capFits : feeCapped → feeFits) (fitsSums : feeFits → sumsMatch)
    (releaseRule : sumsMatch → feeFits → releaseOk) (hCap : feeCapped) : releaseOk := by
  have hFits : feeFits := capFits hCap
  have hFits : sumsMatch := fitsSums hFits

end DaggerOnReuse
