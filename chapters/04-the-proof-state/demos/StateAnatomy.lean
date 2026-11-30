-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StateAnatomy
Lesson 04-01. One proof state that shows every part a goal card can have. The proof takes its
first condition with `fun _ =>`, so that proof has no name you chose, and then splits the goal
with `constructor` (lesson 04-02). Read the card inside the first bullet: which line is the case
tag, which are objects, which are hypotheses, which name carries a dagger, and which line is owed?
-/
namespace StateAnatomy

theorem anatomy (p q r : Prop) (hp : p) (hq : q) : r → p ∧ q :=
  fun _ => by
    constructor
    · exact hp -- @at k1
    · exact hq

end StateAnatomy
