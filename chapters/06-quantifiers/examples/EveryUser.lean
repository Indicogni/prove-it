-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EveryUser
The share policy of chapter 05, now about users. `owner`, `canEdit` and `canView` are predicates
on a type `User`, and each rule speaks about every user at once. Before each step, say which user
the step talks about and what the goal will be after it. Nothing here is about the code of a real
access check.
-/
namespace EveryUser

/-- The owner rule holds for every user, and `alice` is an owner. Can `alice` edit? -/
theorem alice_can_edit (User : Type) (owner canEdit : User → Prop)
    (ownerRule : ∀ u, owner u → canEdit u) (alice : User) (hAlice : owner alice) :
    canEdit alice := by
  have hRule := ownerRule alice -- @at s1 -- @safe
  exact hRule hAlice -- @at s2 -- @safe

/-- Owners may edit, and anyone who may edit may view. Does every owner get to view? -/
theorem owners_can_view (User : Type) (owner canEdit canView : User → Prop)
    (ownerRule : ∀ u, owner u → canEdit u) (viewRule : ∀ u, canEdit u → canView u) :
    ∀ u, owner u → canView u := by
  intro u hu -- @at s3 -- @safe
  exact viewRule u (ownerRule u hu) -- @at s4 -- @safe

end EveryUser
