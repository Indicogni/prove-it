-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PolicyClash
Core exercise (code lens) for lesson 05-05. A teammate wrote four facts about the share policy
for a locked account. Every theorem about that account built green, because the four facts
cannot hold together. You prove the clash, then prove the hypotheses of the witness for the corrected
theorem, which drops the stray fact. The conditions are bare propositions; a real system would make each one a predicate
on a request, which chapter 06's `∀` lets you write.
-/
namespace PolicyClash

/-- The teammate's facts: this user is an owner (`hOwner`); owners are signed in (`ownerRule`);
locked accounts are not signed in (`lockRule`); this account is locked (`hLocked`). -/
-- >>> GAP g1 (core): find the two facts that contradict each other through the rules, and combine them.
theorem lock_rules_clash (owner signedIn locked : Prop) (hOwner : owner)
    (ownerRule : owner → signedIn) (lockRule : locked → ¬signedIn) (hLocked : locked) : False := by
  exact lockRule hLocked (ownerRule hOwner)
-- <<< GAP g1

/-- The corrected theorem drops the stray fact `hOwner`. With the same three rules, a locked
account's user is not its owner. Worked for you. -/
theorem locked_not_owner (owner signedIn locked : Prop) (ownerRule : owner → signedIn)
    (lockRule : locked → ¬signedIn) (hLocked : locked) : ¬owner := by
  intro hOwner
  exact lockRule hLocked (ownerRule hOwner)

/-- Witness for `locked_not_owner`: the theorem applied at `owner := False`,
`signedIn := False` and `locked := True`. The `apply` line is supplied, so the witness is tied to the
theorem; Lean puts the values into each hypothesis, and you prove each one at those values. -/
theorem locked_not_owner_witness : ¬False := by
  apply locked_not_owner False False True
  · -- ownerRule, at these values: False → False
    -- >>> GAP g2 (core): prove ownerRule at the values.
    decide
    -- <<< GAP g2
  · -- lockRule, at these values: True → ¬False
    -- >>> GAP g3 (core): prove lockRule at the values.
    decide
    -- <<< GAP g3
  · -- hLocked, at these values: True
    -- >>> GAP g4 (core): prove hLocked at the values.
    decide
    -- <<< GAP g4

end PolicyClash
