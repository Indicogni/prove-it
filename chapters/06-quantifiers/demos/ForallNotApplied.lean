-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ForallNotApplied
A sharing rule that holds for every user, and one user, `alice`. The proof hands the rule to
`exact` as it is. Read where Lean stops and what it says the two types are.
-/
namespace ForallNotApplied

theorem alice_can_view (User : Type) (canView : User → Prop) (everyone : ∀ u, canView u)
    (alice : User) : canView alice := by
  exact everyone

end ForallNotApplied
