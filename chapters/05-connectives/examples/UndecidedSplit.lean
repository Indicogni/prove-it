-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# UndecidedSplit
Lesson 05-06, code half of the pair "the undecided split": proof by contraposition on the share
policy. The policy file says a user who is not signed in cannot edit; turned around, a user who
can edit is signed in. `signedIn` and `canEdit` are arbitrary propositions with no decision
procedure, so `by_cases` falls back on excluded middle. Same proof shape as `DecidedSplit.lean`;
the axiom line differs.
-/
namespace UndecidedSplit

theorem signed_in_of_contrapositive (signedIn canEdit : Prop)
    (signInRule : ¬signedIn → ¬canEdit) : canEdit → signedIn := by
  intro hEdit -- @at s1 -- @safe
  by_cases hSigned : signedIn -- @at s2 -- @safe
  · exact hSigned -- @at s3 -- @safe
  · exact absurd hEdit (signInRule hSigned) -- @at s4 -- @safe

end UndecidedSplit
