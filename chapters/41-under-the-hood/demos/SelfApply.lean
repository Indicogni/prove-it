-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SelfApply
Lesson 41-01: the identity on propositions, `∀ p : Prop, p → p`, is itself a proposition. Can it
be applied to its own statement? The same question for the identity on types is in
`SelfApplyType.lean`.
-/
namespace SelfApply

/-- Every proposition implies itself. -/
theorem idProp : ∀ p : Prop, p → p := fun _ hp => hp

/-- The identity applied to its own statement, and then to its own proof. -/
theorem idSelf : ∀ p : Prop, p → p := idProp (∀ p : Prop, p → p) idProp

/-- info: 'SelfApply.idSelf' does not depend on any axioms -/
#guard_msgs in
#print axioms idSelf

end SelfApply
