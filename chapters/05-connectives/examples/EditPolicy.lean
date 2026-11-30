-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EditPolicy
Lesson 05-04's code example, "the edit policy", and its Proof Theater model. The share policy
says a user can edit exactly when they are an owner or an editor. Given the two rules that make
up that sentence (`grantRule`, `needRule`), `edit_policy` builds the equivalence with
`constructor` and closes each named goal with `case` (`edit_policy'` takes them in the other
order); `edit_policy_term` builds the same value with `Iff.intro`; `edit_of_owner` uses an
equivalence by taking out the direction it needs. The atoms are bare propositions: the file says
nothing about how a real service decides `canEdit`.
-/
namespace EditPolicy

/-- The policy as an equivalence, built from its two directions in tactic mode. -/
theorem edit_policy (owner editor canEdit : Prop) (grantRule : owner ∨ editor → canEdit)
    (needRule : canEdit → owner ∨ editor) : canEdit ↔ owner ∨ editor := by
  constructor -- @at s1 -- @safe
  case mp => exact needRule -- @at s2 -- @safe
  case mpr => exact grantRule -- @at s3 -- @safe

/-- The same proof with the goals taken in the other order: `case` finds a goal by its name,
wherever it sits in the list. -/
theorem edit_policy' (owner editor canEdit : Prop) (grantRule : owner ∨ editor → canEdit)
    (needRule : canEdit → owner ∨ editor) : canEdit ↔ owner ∨ editor := by
  constructor -- @at u1 -- @safe
  case mpr => exact grantRule -- @at u2 -- @safe
  case mp => exact needRule -- @at u3 -- @safe

/-- The same equivalence as a term: `Iff.intro` takes the left-to-right direction first. -/
theorem edit_policy_term (owner editor canEdit : Prop) (grantRule : owner ∨ editor → canEdit)
    (needRule : canEdit → owner ∨ editor) : canEdit ↔ owner ∨ editor :=
  Iff.intro needRule grantRule

/-- Using the policy: an owner can edit. `hPolicy.mpr` is the direction that ends in `canEdit`. -/
theorem edit_of_owner (owner editor canEdit : Prop) (hPolicy : canEdit ↔ owner ∨ editor)
    (hOwner : owner) : canEdit := by
  exact hPolicy.mpr (Or.inl hOwner) -- @at s4 -- @safe

end EditPolicy
