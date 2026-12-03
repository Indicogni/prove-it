-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Sessions.Hidden
open Sessions

/-- Two sessions: Alice's `"a"` and Bob's `"b"`; then `"a"` is revoked and `"b"` logs out. -/
def s1 : Gate := { issued := ["a"], active := ["a"], revoked := [] }
def s2 : Gate := { issued := ["b", "a"], active := ["b", "a"], revoked := [] }
def s3 : Gate := { issued := ["b", "a"], active := ["b"], revoked := ["a"] }
def s4 : Gate := { issued := ["b", "a"], active := [], revoked := ["a"] }

-- @lesson 26-01
theorem reach_s4 : Reachable s4 :=
  Reach.step s3 s4 (Event.logout "b")
    (Reach.step s2 s3 (Event.revoke "a")
      (Reach.step s1 s2 (Event.login "b")
        (Reach.step Gate.start s1 (Event.login "a") Reach.start
          (Step.login Gate.start "a" (by decide)))
        (Step.login s1 "b" (by decide)))
      (Step.revoke s2 "a" (by decide)))
    (Step.logout s3 "b")

-- @lesson 26-01
#guard authorize pack aliceReads == Decision.allow

/-- Safety on a longer run, through the learner's proof. -/
-- @lesson 26-03
theorem safe_s4 : Safe s4 := safety s4 reach_s4

/-- The payoff on a longer run: Alice's revoked session is denied, though the pack allows her. -/
-- @lesson 26-04
theorem alice_denied_s4 : serve s4 pack "a" aliceReads = Decision.deny :=
  revoked_denied s4 pack "a" aliceReads reach_s4 (by decide)

/-- The invariant is kept by a logout, from a state that holds it. -/
-- @lesson 26-03
theorem inv_after_logout : Inv { issued := ["t1"], active := [], revoked := [] } :=
  inv_step afterLogin { issued := ["t1"], active := [], revoked := [] } (Event.logout "t1")
    inv_step_witness (Step.logout afterLogin "t1")

end Sessions.Hidden
