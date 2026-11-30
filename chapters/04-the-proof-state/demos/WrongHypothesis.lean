-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrongHypothesis
The share service, lesson 04-01. The context holds two facts about a user: signed in, and email
verified. The goal asks for one of them. The proof hands over the other one. What does Lean say,
and which part of its message is the goal?
-/
namespace WrongHypothesis

theorem verified_user (signedIn verified : Prop) (hSigned : signedIn) (hVerified : verified) :
    verified := by
  exact hSigned

end WrongHypothesis
