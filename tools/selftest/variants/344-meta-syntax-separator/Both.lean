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
syntax "allOf[" term,* "]" : term
macro_rules
  | `(allOf[$p]) => `($p)
  | `(allOf[$p, $ps,*]) => `($p ∧ allOf[$ps,*])
-- <<< GAP s1

-- >>> GAP g1 (core): use your tactic.
theorem use_both (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  show allOf[p, q]
  both
-- <<< GAP g1

end Both
