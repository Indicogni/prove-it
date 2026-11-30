-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GateStuckEmergency
Gate 04, read-the-state item `announce_now`. A teammate's attempt for the release pipeline: a
release may be announced once it is merged and deployed, or at once in an emergency. They stated
the last step first with `suffices` and got stuck at the `sorry`. After which step could the goal
no longer be proved, and why?
-/
namespace GateStuckEmergency

theorem announce_now (staged emergency canMerge canDeploy canAnnounce : Prop)
    (deployRule : canMerge → staged → canDeploy)
    (announceRule : canMerge → canDeploy → canAnnounce)
    (emergencyRule : emergency → canAnnounce)
    (hMerge : canMerge) (hStaged : staged) : canAnnounce := by
  suffices hEm : emergency by exact emergencyRule hEm -- @at e1
  sorry -- @at e2

end GateStuckEmergency
