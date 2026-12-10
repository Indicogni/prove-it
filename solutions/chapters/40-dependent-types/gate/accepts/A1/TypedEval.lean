-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TypedEval
Gate 40: a configuration language small enough to read in one sitting. A term is a number, a
flag, a sum, a comparison of two numbers, or a choice between two terms on a flag. Every term
carries its type in its own type, `Term t`, so a sum of a number and a flag cannot even be
written. You write the evaluator and a constant folder, then state and prove what makes the folder
safe to run before the evaluator. Nothing here models variables, errors at run time or the cost of
evaluation.
-/
namespace TypedEval

/-- The two types of the language: numbers and flags. -/
inductive Ty where
  | num
  | flag
  deriving DecidableEq

/-- What a value of each type is in Lean: a number is a `Nat`, a flag is a `Bool`. It is an
`abbrev`, so Lean unfolds it while it checks types: for `+`, `Ty.num.denote` is `Nat`. -/
abbrev Ty.denote : Ty → Type
  | num => Nat
  | flag => Bool

/-- The terms of the language, indexed by their type: `Term Ty.num` holds the terms whose value is
a number, `Term Ty.flag` those whose value is a flag. -/
inductive Term : Ty → Type where
  /-- A number written in the configuration. -/
  | lit (n : Nat) : Term Ty.num
  /-- A flag written in the configuration. -/
  | bool (b : Bool) : Term Ty.flag
  /-- The sum of two numbers. -/
  | add (a b : Term Ty.num) : Term Ty.num
  /-- Whether the first number is at most the second. -/
  | le (a b : Term Ty.num) : Term Ty.flag
  /-- `a` when the flag `c` is true, `b` otherwise; both branches have the same type `t`. -/
  | ite {t : Ty} (c : Term Ty.flag) (a b : Term t) : Term t

/-- The folder of an earlier attempt, kept for comparison: it "folds" a sum by keeping its left side
and dropping the right one. -/
def Term.keepLeft {t : Ty} : Term t → Term t
  | lit n => lit n
  | bool b => bool b
  | add a _ => a.keepLeft
  | le a b => le a.keepLeft b.keepLeft
  | ite c a b => ite c.keepLeft a.keepLeft b.keepLeft

/-- The folder of another earlier attempt, kept for comparison: it writes every literal `n` as the sum
`n + 0`. -/
def Term.padZero {t : Ty} : Term t → Term t
  | lit n => add (lit n) (lit 0)
  | bool b => bool b
  | add a b => add a.padZero b.padZero
  | le a b => le a.padZero b.padZero
  | ite c a b => ite c.padZero a.padZero b.padZero

/-- The value of a term: a `Nat` for a number term, a `Bool` for a flag term. -/
-- >>> GAP s1 (gate): the value of a term, one equation per constructor.
def Term.eval {t : Ty} (e : Term t) : t.denote :=
  match e with
  | lit n => n
  | bool b => b
  | add a b => a.eval + b.eval
  | le a b => decide (a.eval ≤ b.eval)
  | ite c a b => if c.eval then a.eval else b.eval
-- <<< GAP s1

/-- Constant folding: a sum whose two sides fold to literals becomes one literal; every other term
keeps its constructor and folds its parts. -/
-- >>> GAP s2 (gate): constant folding, one equation per constructor.
def Term.fold {t : Ty} (e : Term t) : Term t :=
  match e with
  | lit n => lit n
  | bool b => bool b
  | add a b =>
    match a.fold, b.fold with
    | lit x, lit y => lit (x + y)
    | a', b' => add a' b'
  | le a b => le a.fold b.fold
  | ite c a b => ite c.fold a.fold b.fold
-- <<< GAP s2

/-- The statement that a folder `f` never changes the value of a term. -/
-- >>> GAP s3 (statement): a folder never changes the value of any term, of either type.
def KeepsValue (f : {t : Ty} → Term t → Term t) : Prop :=
  (∀ e : Term Ty.num, (f e).eval = e.eval) ∧ (∀ e : Term Ty.flag, (f e).eval = e.eval)
-- <<< GAP s3

/-- The statement that running a folder `f` a second time changes nothing. -/
-- >>> GAP s4 (statement): folding a term a second time changes nothing.
def TwiceIsOnce (f : {t : Ty} → Term t → Term t) : Prop :=
  (∀ e : Term Ty.num, f (f e) = f e) ∧ (∀ e : Term Ty.flag, f (f e) = f e)
-- <<< GAP s4

-- >>> GAP helpers (gate): your own definitions and lemmas.
/-- Helper: the property at every term of every type. -/
theorem eval_fold_all {t : Ty} (e : Term t) : e.fold.eval = e.eval := by
  induction e with
  | lit n => rfl
  | bool b => rfl
  | add a b iha ihb =>
    simp only [Term.fold, Term.eval]
    rw [← iha, ← ihb]
    cases a.fold with
    | lit x =>
      cases b.fold with
      | lit y => rfl
      | add c d => rfl
      | ite c d f => rfl
    | add c d => rfl
    | ite c d f => rfl
  | le a b iha ihb => simp only [Term.fold, Term.eval, iha, ihb]
  | ite c a b ihc iha ihb => simp only [Term.fold, Term.eval, ihc, iha, ihb]

/-- Helper: the property at every term of every type. -/
theorem fold_fold_all {t : Ty} (e : Term t) : e.fold.fold = e.fold := by
  induction e with
  | lit n => rfl
  | bool b => rfl
  | add a b iha ihb =>
    simp only [Term.fold]
    revert iha ihb
    cases a.fold <;> cases b.fold <;> intro iha ihb <;> simp only [Term.fold] at iha ihb ⊢ <;>
      simp only [iha, ihb]
  | le a b iha ihb => simp only [Term.fold, iha, ihb]
  | ite c a b ihc iha ihb => simp only [Term.fold, ihc, iha, ihb]
-- <<< GAP helpers

/-- Your folder keeps the value of every term. -/
theorem eval_fold : KeepsValue @Term.fold := by
  -- >>> GAP g1 (gate): prove your statement for your `eval` and `fold`.
  exact ⟨fun e => eval_fold_all e, fun e => eval_fold_all e⟩
  -- <<< GAP g1

/-- Folding a folded term changes nothing. -/
theorem fold_fold : TwiceIsOnce @Term.fold := by
  -- >>> GAP g2 (gate): prove your statement for your `fold`.
  exact ⟨fun e => fold_fold_all e, fun e => fold_fold_all e⟩
  -- <<< GAP g2

/-- Kill: dropping the right side of a sum changes a value. -/
theorem kills_keepLeft : ¬ KeepsValue @Term.keepLeft := by
  -- >>> GAP g3 (gate): one term is enough.
  intro h
  exact absurd (h.1 (Term.add (Term.lit 1) (Term.lit 2))) (by decide)
  -- <<< GAP g3

/-- Kill: padding twice is not padding once. -/
theorem kills_padZero : ¬ TwiceIsOnce @Term.padZero := by
  -- >>> GAP g4 (gate): one term is enough.
  intro h
  have h1 := h.1 (Term.lit 1)
  cases h1
  -- <<< GAP g4

end TypedEval
