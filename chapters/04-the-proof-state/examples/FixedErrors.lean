-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FixedErrors
Lesson 04-06. The three failing proofs of the lesson, each with its cause repaired and its
statement unchanged except where the statement was the cause. Each theorem says which demo it
repairs.
-/
namespace FixedErrors

/-- Repairs `demos/SwappedNames.lean`: the conditions are named in the order the statement lists
them. -/
theorem may_comment (canView verified canComment : Prop)
    (commentRule : canView → verified → canComment) :
    canView → verified → canComment := by
  intro hView -- @at f1 -- @safe
  intro hVerified -- @at f2 -- @safe
  apply commentRule -- @at f3 -- @choice
  · exact hView -- @at f4 -- @safe
  · exact hVerified -- @at f5 -- @safe

/-- Repairs `demos/WrongRuleApplied.lean`: the same statement, proved through the link rule. -/
theorem may_view (invited member linkUser canView : Prop)
    (inviteRule : invited → member) (memberRule : member → canView)
    (linkRule : linkUser → canView) (hLink : linkUser) : canView := by
  exact linkRule hLink -- @at f6 -- @safe

/-- Repairs `demos/MissingHypothesis.lean`: the statement now names the middle link `hbc`. -/
theorem dvd_chain (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) : a ∣ d := by
  have hac : a ∣ c := Nat.dvd_trans hab hbc -- @at f7 -- @safe
  exact Nat.dvd_trans hac hcd -- @at f8 -- @safe

end FixedErrors
