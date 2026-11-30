-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClassicalBasics
Warm-up for lesson 05-06: two worked proofs, each followed by a faded proof of the same shape.
The first pair splits on a proposition with `by_cases`; the second proves a statement by
contradiction with `Classical.byContradiction`. All four depend on `Classical.choice`. It
leaves out every connective beyond `¬` and `→`.
-/
namespace ClassicalBasics

/-- Worked: proof by cases on `p`. If `q` follows from `p` and from `¬p`, then `q` holds. -/
theorem cases_on_p (p q : Prop) (hpq : p → q) (hnpq : ¬p → q) : q := by
  by_cases hp : p
  · exact hpq hp
  · exact hnpq hp

/-- Faded: the same split, on `q`. -/
theorem cases_on_q (q r : Prop) (hqr : q → r) (hnqr : ¬q → r) : r := by
  by_cases hq : q
  · exact hqr hq
  · -- the case where q fails
    -- >>> GAP g1 (warm-up): the case where q fails; finish as the worked proof does.
    exact hnqr hq
    -- <<< GAP g1

/-- Worked: proof by contradiction. To prove `p`, assume `¬p` and reach `False`. -/
theorem not_not_elim (p : Prop) (h : ¬¬p) : p := by
  apply Classical.byContradiction
  intro hnp
  exact h hnp

/-- Faded: proof by contraposition has the same shape. -/
theorem of_contrapositive (p q : Prop) (h : ¬q → ¬p) (hp : p) : q := by
  apply Classical.byContradiction
  intro hnq
  -- >>> GAP g2 (warm-up): reach False from h, hnq and hp.
  exact h hnq hp
  -- <<< GAP g2

/-- Witnesses: each theorem applied with every atom `True`, one `decide` per hypothesis. -/
theorem cases_on_p_witness : True :=
  cases_on_p True True (by decide) (by decide)

theorem cases_on_q_witness : True :=
  cases_on_q True True (by decide) (by decide)

theorem not_not_elim_witness : True :=
  not_not_elim True (by decide)

theorem of_contrapositive_witness : True :=
  of_contrapositive True True (by decide) (by decide)

end ClassicalBasics
