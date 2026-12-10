-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). Gate 40 is stage IV: the learner writes `Term.eval`, `Term.fold`
-- and the two statements `KeepsValue f` and `TwiceIsOnce f`, about any folder `f` (as `Prop`
-- definitions: a learner theorem in a statement GAP would have its header copied into the starter
-- by the challenge rebuild, and a theorem the challenge lacks cannot be named by a hidden check,
-- Prove.shadowFindings; a closed `Prop` could not be vacuity-guarded, since an always-true
-- statement refutes no locked theorem). The kills refute the always-true statements with the two
-- supplied wrong folders; `eval_fold` and `fold_fold` refute the always-false ones. The `#guard`s pin `eval` on
-- each constructor (they catch `<` for `≤` and swapped or ignored `ite` branches); the `matches`
-- guards pin `fold` on small terms (no folding, folding only an add of two literal operands,
-- an off-by-one sum, and a `le` folded to a flag, which the requirement does not ask for); the two
-- `use_` theorems apply the learner's statements with the statement the course means, so a weaker,
-- narrower or vacuous statement fails here. Either orientation of each equation is accepted, with
-- `t` implicit or explicit, as one conjunct per type (`cases t`, then `.1`/`.2`), or said of a term
-- `e'` with `e' = f e` (applied at `rfl`); `accepts/A1` and `accepts/A2` keep the last two passing.
namespace TypedEval.Hidden
open TypedEval

-- @lesson 40-01
#guard (Term.add (Term.lit 2) (Term.lit 3)).eval == 5

-- @lesson 40-01
#guard (Term.le (Term.lit 2) (Term.lit 2)).eval == true

-- @lesson 40-01
#guard (Term.le (Term.lit 3) (Term.lit 2)).eval == false

-- @lesson 40-01
#guard (Term.ite (Term.le (Term.lit 3) (Term.lit 2)) (Term.lit 10) (Term.lit 20)).eval == 20

-- @lesson 40-01
#guard (Term.ite (Term.bool true) (Term.bool false) (Term.bool true)).eval == false

-- @lesson 40-01
#guard (Term.add (Term.ite (Term.bool false) (Term.lit 1) (Term.lit 4)) (Term.lit 5)).eval == 9

-- Folding a sum of two literals gives one literal holding the sum.
-- @lesson 40-02
#guard (Term.add (Term.lit 2) (Term.lit 3)).fold matches Term.lit 5

-- Folding works from the leaves up: a nested sum of literals becomes one literal.
-- @lesson 40-02
#guard (Term.add (Term.add (Term.lit 1) (Term.lit 2)) (Term.lit 3)).fold matches Term.lit 6

-- A comparison keeps its constructor; only its parts are folded.
-- @lesson 40-02
#guard (Term.le (Term.add (Term.lit 1) (Term.lit 1)) (Term.lit 2)).fold matches
  Term.le (Term.lit 2) (Term.lit 2)

-- A choice keeps its branches in place and folds each part.
-- @lesson 40-02
#guard (Term.ite (Term.bool true) (Term.add (Term.lit 1) (Term.lit 1)) (Term.lit 0)).fold matches
  Term.ite (Term.bool true) (Term.lit 2) (Term.lit 0)

-- A sum with a side that is not a literal after folding stays a sum, with its parts folded.
-- @lesson 40-02
#guard (Term.add (Term.ite (Term.bool true) (Term.lit 1) (Term.lit 2))
    (Term.add (Term.lit 3) (Term.lit 4))).fold matches
  Term.add (Term.ite (Term.bool true) (Term.lit 1) (Term.lit 2)) (Term.lit 7)

/-- Hidden check: the learner's `KeepsValue`, through `eval_fold`, for every term of every type. -/
-- @lesson 40-02
theorem use_eval_fold {t : Ty} (e : Term t) : e.fold.eval = e.eval := by
  have h : KeepsValue @Term.fold := eval_fold
  unfold KeepsValue at h
  first
  | exact h e
  | exact (h e).symm
  | exact h _ e
  | exact (h _ e).symm
  | exact h (t := t) e
  | exact (h (t := t) e).symm
  | exact h e _ rfl
  | exact (h e _ rfl).symm
  | exact h _ e _ rfl
  | exact (h _ e _ rfl).symm
  | (cases t <;> first
      | exact h.1 e
      | exact h.2 e
      | exact (h.1 e).symm
      | exact (h.2 e).symm)
  | fail "your statement `KeepsValue` must say, for every type `t` and every `e : Term t`, that `(f e).eval = e.eval`"

/-- Hidden check: the learner's `TwiceIsOnce`, through `fold_fold`, for every term of every type. -/
-- @lesson 40-02
theorem use_fold_fold {t : Ty} (e : Term t) : e.fold.fold = e.fold := by
  have h : TwiceIsOnce @Term.fold := fold_fold
  unfold TwiceIsOnce at h
  first
  | exact h e
  | exact (h e).symm
  | exact h _ e
  | exact (h _ e).symm
  | exact h (t := t) e
  | exact (h (t := t) e).symm
  | exact h e _ rfl
  | exact (h e _ rfl).symm
  | exact h _ e _ rfl
  | exact (h _ e _ rfl).symm
  | (cases t <;> first
      | exact h.1 e
      | exact h.2 e
      | exact (h.1 e).symm
      | exact (h.2 e).symm)
  | fail "your statement `TwiceIsOnce` must say, for every type `t` and every `e : Term t`, that `f (f e) = f e`"

/-- Witness: `eval_fold` on a term with a choice, a comparison and a sum. -/
-- @lesson 40-02
theorem eval_fold_witness :
    (Term.ite (Term.le (Term.lit 1) (Term.lit 2)) (Term.add (Term.lit 3) (Term.lit 4)) (Term.lit 0)).fold.eval =
      (Term.ite (Term.le (Term.lit 1) (Term.lit 2)) (Term.add (Term.lit 3) (Term.lit 4)) (Term.lit 0)).eval :=
  use_eval_fold _

/-- Witness: `fold_fold` on a nested sum. -/
-- @lesson 40-02
theorem fold_fold_witness :
    (Term.add (Term.add (Term.lit 1) (Term.lit 2)) (Term.ite (Term.bool false) (Term.lit 0) (Term.lit 5))).fold.fold =
      (Term.add (Term.add (Term.lit 1) (Term.lit 2)) (Term.ite (Term.bool false) (Term.lit 0) (Term.lit 5))).fold :=
  use_fold_fold _

end TypedEval.Hidden
