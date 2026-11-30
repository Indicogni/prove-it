-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShareCheck
The share service, lesson 04-01. Each atom is a statement about one request: `signedIn` (the user
is signed in), `verified` (the user's email address is verified), `member` (the user is a member of
the document's workspace), `canView` (the user may view the document). Each rule is a hypothesis
that connects them. The atoms are bare propositions; nothing here is about the code of a real
service. Before each step, read the proof state: what may you use, and what is left to show?
-/
namespace ShareCheck

/-- A user who is signed in and verified. Which of the two facts does the goal ask for? -/
theorem verified_user (signedIn verified : Prop) (hSigned : signedIn) (hVerified : verified) :
    verified := by
  exact hVerified -- @at a1 -- @safe

/-- A rule in the context: members may view. Which name in the context ends in the goal, and
what does it need first? -/
theorem may_view (member canView : Prop) (viewRule : member → canView) (hMember : member) :
    canView := by
  exact viewRule hMember -- @at a2 -- @safe

/-- The proof of `signedIn` arrives through `fun _ =>`, without a name you chose. How does the
state list it? -/
theorem keep_verified (signedIn verified : Prop) (hVerified : verified) : signedIn → verified :=
  fun _ => by
    exact hVerified -- @at a3 -- @safe

end ShareCheck
