-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ReleasePipeline
Gate 04: six proofs about a release pipeline. Each condition (the tests pass, the change is
reviewed, the build is staged, …) is a bare proposition, and each pipeline rule is a hypothesis
that turns some conditions into another. The file leaves out what a test, a review or a deploy
is, and whether the real pipeline follows these rules.
-/
namespace ReleasePipeline

theorem merge_and_sign (testsPass reviewed signed canMerge : Prop)
    (mergeRule : testsPass → reviewed → canMerge)
    (hTests : testsPass) (hReview : reviewed) (hSigned : signed) :
    signed ∧ canMerge ∧ testsPass := by
  constructor
  · exact hSigned
  · -- the second goal: canMerge ∧ testsPass
    constructor
    · -- the first goal of this split
      -- >>> GAP g1 (core): close the first goal of this split.
      apply mergeRule
      · exact hTests
      · exact hReview
      -- <<< GAP g1
    · -- the second goal of this split
      -- >>> GAP g2 (core): close the second goal of this split.
      exact hTests
      -- <<< GAP g2

theorem deploy_backward (testsPass reviewed staged canMerge canDeploy : Prop)
    (mergeRule : testsPass → reviewed → canMerge)
    (deployRule : canMerge → staged → canDeploy) :
    testsPass → reviewed → staged → canDeploy := by
  intro hTests hReview hStaged
  -- >>> GAP g3 (core): work backward from canDeploy with apply, one rule at a time.
  apply deployRule
  · apply mergeRule
    · assumption
    · assumption
  · assumption
  -- <<< GAP g3

theorem announce_forward (testsPass reviewed staged canMerge canDeploy canAnnounce : Prop)
    (mergeRule : testsPass → reviewed → canMerge)
    (deployRule : canMerge → staged → canDeploy)
    (announceRule : canMerge → canDeploy → canAnnounce)
    (hTests : testsPass) (hReview : reviewed) (hStaged : staged) : canAnnounce := by
  have hMerge : canMerge := mergeRule hTests hReview
  have hDeploy : canDeploy := by
    -- >>> GAP g4 (core): prove canDeploy from the facts above.
    exact deployRule hMerge hStaged
    -- <<< GAP g4
  -- >>> GAP g5 (core): finish the proof with the named facts hMerge and hDeploy.
  exact announceRule hMerge hDeploy
  -- <<< GAP g5

theorem merge_term (testsPass reviewed signed canMerge : Prop)
    (mergeRule : testsPass → reviewed → canMerge)
    (hTests : testsPass) (hReview : reviewed) (hSigned : signed) : canMerge ∧ signed :=
  -- >>> GAP g6 (core): write a term after `:=`, with no `by`.
  ⟨mergeRule hTests hReview, hSigned⟩
  -- <<< GAP g6

axiom alwaysOnCall (onCall : Prop) : onCall

theorem deploy_now (testsPass reviewed staged hotfix onCall canMerge canDeploy : Prop)
    (mergeRule : testsPass → reviewed → canMerge)
    (deployRule : canMerge → staged → canDeploy)
    (hotfixRule : hotfix → onCall → canDeploy)
    (hTests : testsPass) (hReview : reviewed) (hStaged : staged) (hHotfix : hotfix) :
    canDeploy := by
  -- >>> GAP g7 (core): prove canDeploy; the teammate's hotfix route is stuck.
  apply hotfixRule
  · exact hHotfix
  · exact alwaysOnCall onCall
  -- <<< GAP g7

theorem announce_now (staged emergency canMerge canDeploy canAnnounce : Prop)
    (deployRule : canMerge → staged → canDeploy)
    (announceRule : canMerge → canDeploy → canAnnounce)
    (emergencyRule : emergency → canAnnounce)
    (hMerge : canMerge) (hStaged : staged) : canAnnounce := by
  -- >>> GAP g8 (core): prove canAnnounce; the teammate's emergency route is stuck.
  suffices hDeploy : canDeploy by exact announceRule hMerge hDeploy
  exact deployRule hMerge hStaged
  -- <<< GAP g8

end ReleasePipeline
