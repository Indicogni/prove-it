-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FeedTheWrongFact
The share service, lesson 04-01. Members may view (`viewRule : member → canView`), and invited
users are members (`inviteRule : invited → member`). This user was invited. The proof hands the
invitation straight to the view rule. What does Lean say, and which part of its message names what
the rule wanted?
-/
namespace FeedTheWrongFact

theorem may_view_invited (invited member canView : Prop)
    (inviteRule : invited → member) (viewRule : member → canView) (hInvited : invited) :
    canView := by
  exact viewRule hInvited

end FeedTheWrongFact
