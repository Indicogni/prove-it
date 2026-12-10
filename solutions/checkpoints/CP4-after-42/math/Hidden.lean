-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; the shipped `check.toml` holds no answers). CP4 spec item,
  mathematics variant (CURRICULUM §4.8, CP4 row: timed, unseen domain, write a contract, audit three
  fixtures; AUTHORING §5.1 kind 5, kills and witnesses). Part A: the prose "the shortest shift
  above zero after which the sequence is the same sequence; a sequence that never repeats has no
  period, and the shift by 0 does not count" is pinned by four reference sequences (`parity` 2;
  `flat` 1; `late` 3, whose shift by 1 agrees at place 0; `pairs` 6, where no single place tells every
  shorter shift apart: at an even place the shift by 1 agrees, at an odd one the shift by 5), a
  family (`cyc p`, p), three wrong periods (`parity` 4: a period that is not the
  shortest; `late` 1: a shift that agrees somewhere but not everywhere; `parity` 0: the shift by 0),
  a sequence with no period (`ramp`), a family of wrong periods (`cyc (2 * p)`, p) and three
  consequences (`period_unique`, `period_repeat`, `period_of_step`). Readings these catch, each a
  file under `vacuity/extra/`: any period instead of the shortest (`not_period_parity_four`), 0
  allowed (`not_period_parity_zero`), "some term repeats" (`not_period_late_one`), shortness checked
  at place 0 only (`period_late`), every term differs for a shorter shift (`period_late`, `period_pairs`),
  one place where every shorter shift fails, the quantifiers of "every shorter shift fails somewhere"
  swapped (`period_pairs`; master fixer: `tide` 4 let that reading through, since place 0 tells all
  its shorter shifts apart),
  the bound `q ≤ p` (`period_parity`), the largest shift instead of the shortest (`period_parity`).
  Not caught: a reading that ignores place 0 ("repeats from place 1 on"), since no reference
  sequence differs from a periodic one at place 0 only. Part B: VERDICTS.toml against the protected
  copy in this folder. Interleaves 06-04 and 06-05 (quantifier order: "some term" against "every
  term"), 12-01, 12-02 and 12-04 (kills and witnesses), 07 and 10-02 (`omega` on remainders by a
  numeral), 12-06 and 41-05 (audit with evidence), 36-05 or 26-05 (`ai-check --against`), 41-03
  (axioms).
-/
namespace Period.Hidden
open Period

/-- Witness: the family theorem applies at `p = 5`. -/
-- @lesson 12-02
theorem period_cyc_witness : IsPeriod (cyc 5) 5 :=
  period_cyc 5 (by decide)

/-- Witness: the family of wrong periods applies at `p = 3`. -/
-- @lesson 12-02
theorem not_period_cyc_double_witness : ¬ IsPeriod (cyc (2 * 3)) 3 :=
  not_period_cyc_double 3 (by decide)

/-- Witness: both hypotheses of `period_unique` hold at once, for `parity` and 2. -/
-- @lesson 12-02
theorem period_unique_witness : (2 : Nat) = 2 :=
  period_unique parity 2 2 period_parity period_parity

/-- Witness: the hypothesis of `period_repeat` holds, for `pairs` and 6. -/
-- @lesson 12-02
theorem period_repeat_witness : pairs (7 + 6) = pairs 7 :=
  period_repeat pairs 6 period_pairs 7

/-- Witness: the hypothesis of `period_of_step` holds, for `flat`. -/
-- @lesson 12-02
theorem period_of_step_witness : IsPeriod flat 1 :=
  period_of_step flat (fun _ => rfl)

end Period.Hidden
