-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Both
Selftest item for `meta = "same-file"` (shaped like Gate 43): the learner writes a tactic macro,
and the course's hidden suite, appended to a copy of this file, uses it on unseen goals.
-/
namespace Both

-- >>> GAP s1 (core): a tactic `both` that proves a conjunction from two hypotheses.
macro "both" : tactic => `(tactic| (constructor <;> assumption))
/-- The constant one, under its new name. -/
def newOne : Nat := 1
/-- The first name of the constant one. -/
@[deprecated newOne (since := "2027-01-15")]
def oldOne : Nat := 1
-- <<< GAP s1

-- >>> GAP g1 (core): use your tactic.
theorem use_both (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  both
-- <<< GAP g1

end Both
