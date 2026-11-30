-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GateStuckHotfix
Gate 04, read-the-state item `deploy_now`. A teammate's attempt for the release pipeline: the
build may deploy through the normal route (merge, then stage) or through the hotfix route. They
chose the hotfix route and got stuck at the `sorry`. After which step could the goal no longer be
proved, and why?
-/
namespace GateStuckHotfix

theorem deploy_now (testsPass reviewed staged hotfix onCall canMerge canDeploy : Prop)
    (mergeRule : testsPass → reviewed → canMerge)
    (deployRule : canMerge → staged → canDeploy)
    (hotfixRule : hotfix → onCall → canDeploy)
    (hTests : testsPass) (hReview : reviewed) (hStaged : staged) (hHotfix : hotfix) :
    canDeploy := by
  apply hotfixRule -- @at h1
  · exact hHotfix -- @at h2
  · sorry -- @at h3

end GateStuckHotfix
