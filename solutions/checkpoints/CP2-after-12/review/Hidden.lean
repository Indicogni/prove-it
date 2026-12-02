-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes moved from the shipped `checkpoints/CP2-after-12/review/check.toml` (answer-leak lint).
  Maintainer notes (not learner text). CP2 review (AUTHORING §7.11, §5.1 kind 7): one flaw, a vacuous
  hypothesis. The teammate's `businessHours` swaps the bounds (`17 ≤ t ∧ t ≤ 9`), so no hour meets
  it, `omega` closes `fee_small` from the clash alone, and the linter names `ha` as unused. The pull
  request's own text passes with that warning. Under it the course adds `hours_examples` (every hour
  from 9 to 17 in, 8 and 18 out), whose GAP is the starter's `sorry`, so `expect` names it. The fix
  restores the definition, graded as a learner definition by `hours_examples` (a definition that
  lists 9 and 17 fails its first part) and by the hidden witness at 9:00, which applies `fee_small`;
  and it proves the bound through the `if` of `fee` (`simp [hb]` then `omega`), now using `ha`.
  Deviations (fixer round, recorded in DECISIONS/open-CP2-requests.md §4.5): `expect` names the
  course-added `sorry` of `hours_examples`, not the flaw's own symptom (the unused-variable warning
  on `ha`), because the outcome grammar has no "sorry plus linter" form; `kills` lists
  `hours_examples` as §7.8 asks for an item with `learner_defs` (it is a locked theorem about the
  learner's definition, not a kind-5 statement item). The hidden `#guard fee 9 499 == 4` was removed:
  it tested the supplied `fee`, which the learner cannot change. `fee_small` and the first part of
  `hours_examples` already pin `businessHours` to the hours 9 to 17.
  Interleaves 12-02 (vacuity, witness, the linter clue), 12-03 (`/` rounds down), 10-01 (`simp`
  with a hypothesis), 07-05 (`omega`), 06 (a statement about every hour). Policy: the CP2 policy,
  graded by `./prove check --checkpoint 2` (DECISIONS/open-CP2-requests.md §1-2, resolved).
-/
namespace CardFee.Hidden
open CardFee

/-- Witness: a payment of 300 cents at 9:00 meets both hypotheses of `fee_small`. -/
-- @lesson 12-02
theorem fee_small_witness : fee 9 300 ≤ 5 :=
  fee_small 9 300 (hours_examples.1 9 (by decide) (by decide)) (by decide)

end CardFee.Hidden
