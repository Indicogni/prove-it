-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Decider
Reflect capstone, part `decider`. A statement built from `∧`, `∨`, `¬`, `→`, `↔`, `True`, `False`
and numbered atoms is written as data, a `Formula`. `Formula.eval` says what a formula means when
each atom is a proposition. You write the same reading with a truth value for each atom, a
function that runs, and the truth-table decider `Formula.taut`. Then you prove that the decider
never says `true` for a formula that can be false (`sound`) and never says `false` for one that
is true in every row (`complete`). Part `tactic` turns `sound` into a tactic.
-/
namespace Decider

/-! ## The formula language -/

/-- A statement built from numbered atoms with the propositional connectives. -/
inductive Formula where
  | atom (i : Nat)
  | tru
  | fls
  | not (a : Formula)
  | and (a b : Formula)
  | or (a b : Formula)
  | imp (a b : Formula)
  | iff (a b : Formula)
  deriving Repr, DecidableEq

/-- What a formula says, given a proposition for each atom (an atom past the end means `False`). -/
def Formula.eval (env : List Prop) : Formula → Prop
  | Formula.atom i => env.getD i False
  | Formula.tru => True
  | Formula.fls => False
  | Formula.not a => ¬ a.eval env
  | Formula.and a b => a.eval env ∧ b.eval env
  | Formula.or a b => a.eval env ∨ b.eval env
  | Formula.imp a b => a.eval env → b.eval env
  | Formula.iff a b => (a.eval env ↔ b.eval env)

/-- Every list of `n` truth values: the rows of the truth table for `n` atoms. -/
def assignments : Nat → List (List Bool)
  | 0 => [[]]
  | n + 1 => (assignments n).flatMap fun v => [true :: v, false :: v]

/-- Three formulas the file uses: excluded middle, Peirce's law and one law of De Morgan. -/
def emF : Formula := Formula.or (Formula.atom 0) (Formula.not (Formula.atom 0))

/-- Peirce's law, `((p → q) → p) → p`, with `p` as atom 0 and `q` as atom 1. -/
def peirceF : Formula :=
  Formula.imp (Formula.imp (Formula.imp (Formula.atom 0) (Formula.atom 1)) (Formula.atom 0))
    (Formula.atom 0)

/-- `¬ (p ∧ q) ↔ ¬ p ∨ ¬ q`, with `p` as atom 0 and `q` as atom 1. -/
def deMorganF : Formula :=
  Formula.iff (Formula.not (Formula.and (Formula.atom 0) (Formula.atom 1)))
    (Formula.or (Formula.not (Formula.atom 0)) (Formula.not (Formula.atom 1)))

/-! ## Your definitions -/

-- >>> GAP s1 (capstone): the formula's truth value when atom `i` has the value `v.getD i false`
def Formula.evalB (v : List Bool) (f : Formula) : Bool :=
  match f with
  | Formula.atom i => v.getD i false
  | Formula.tru => true
  | Formula.fls => false
  | Formula.not a => !a.evalB v
  | Formula.and a b => a.evalB v && b.evalB v
  | Formula.or a b => a.evalB v || b.evalB v
  | Formula.imp a b => !a.evalB v || b.evalB v
  | Formula.iff a b => a.evalB v == b.evalB v
-- <<< GAP s1

-- >>> GAP s2 (capstone): `true` when the formula is `true` in every row of the table for `n` atoms
def Formula.taut (n : Nat) (f : Formula) : Bool :=
  (assignments n).foldr (fun v acc => f.evalB v && acc) true
-- <<< GAP s2

-- >>> GAP helpers (optional): your own lemmas, if you want them
/-- Reading each proposition as a truth value (classically) agrees with `getD` on atoms. -/
theorem getD_decide (env : List Prop) (i : Nat) :
    (env.map fun p => @decide p (Classical.propDecidable p)).getD i false = true ↔
      env.getD i False := by
  induction env generalizing i with
  | nil => simp
  | cons p ps ih =>
    cases i with
    | zero => simp
    | succ k =>
      simp only [List.map_cons, List.getD_cons_succ]
      exact ih k

/-- Every row of the table for `n` atoms has `n` entries. -/
theorem length_of_mem_assignments :
    ∀ (n : Nat) (v : List Bool), v ∈ assignments n → v.length = n
  | 0, v, h => by simp [assignments] at h; simp [h]
  | n + 1, v, h => by
    simp only [assignments, List.mem_flatMap] at h
    obtain ⟨w, hw, hv⟩ := h
    have := length_of_mem_assignments n w hw
    simp at hv
    rcases hv with rfl | rfl <;> simp [this]
-- <<< GAP helpers

/-! ## The locked theorems -/

/-- The truth-value reading agrees with the meaning, for every formula, when each atom's truth
value is that of its proposition (read classically). -/
theorem eval_iff (env : List Prop) :
    ∀ f : Formula,
      f.evalB (env.map fun p => @decide p (Classical.propDecidable p)) = true ↔ f.eval env := by
  -- >>> GAP g1 (capstone): one case per constructor
  intro f
  induction f with
  | atom i => exact getD_decide env i
  | tru => simp [Formula.evalB, Formula.eval]
  | fls => simp [Formula.evalB, Formula.eval]
  | not a ih =>
    simp only [Formula.evalB, Formula.eval, Bool.not_eq_true', ← ih]
    cases a.evalB (env.map fun p => @decide p (Classical.propDecidable p)) <;> simp
  | and a b iha ihb => simp only [Formula.evalB, Formula.eval, Bool.and_eq_true, iha, ihb]
  | or a b iha ihb => simp only [Formula.evalB, Formula.eval, Bool.or_eq_true, iha, ihb]
  | imp a b iha ihb =>
    simp only [Formula.evalB, Formula.eval, Bool.or_eq_true, Bool.not_eq_true', ← iha, ← ihb]
    cases a.evalB (env.map fun p => @decide p (Classical.propDecidable p)) <;> simp
  | iff a b iha ihb =>
    simp only [Formula.evalB, Formula.eval, ← iha, ← ihb]
    cases a.evalB (env.map fun p => @decide p (Classical.propDecidable p)) <;>
      cases b.evalB (env.map fun p => @decide p (Classical.propDecidable p)) <;> simp
  -- <<< GAP g1

/-- Every list of truth values is a row of the table for its length. -/
theorem mem_assignments : ∀ v : List Bool, v ∈ assignments v.length := by
  -- >>> GAP g2 (capstone): induction on `v`
  intro v
  induction v with
  | nil => simp [assignments]
  | cons b v ih =>
    simp only [assignments, List.length_cons, List.mem_flatMap]
    exact ⟨v, ih, by cases b <;> simp⟩
  -- <<< GAP g2

/-- Soundness: when the decider says `true` for as many atoms as there are propositions, the
formula holds for those propositions. -/
theorem sound (env : List Prop) (f : Formula) (h : f.taut env.length = true) : f.eval env := by
  -- >>> GAP g3 (capstone): the row that reads each proposition as a truth value
  rw [← eval_iff]
  have key : ∀ rows : List (List Bool), rows.foldr (fun v acc => f.evalB v && acc) true = true →
      ∀ v ∈ rows, f.evalB v = true := by
    intro rows
    induction rows with
    | nil => simp
    | cons w ws ih =>
      intro hr v hv
      simp only [List.foldr_cons, Bool.and_eq_true] at hr
      simp only [List.mem_cons] at hv
      rcases hv with rfl | hv
      · exact hr.1
      · exact ih hr.2 v hv
  apply key _ h
  have hlen := mem_assignments (env.map fun p => @decide p (Classical.propDecidable p))
  rwa [List.length_map] at hlen
  -- <<< GAP g3

/-- Completeness: when the formula is `true` in every row with `n` entries, the decider says
`true`. -/
theorem complete (n : Nat) (f : Formula)
    (h : ∀ v : List Bool, v.length = n → f.evalB v = true) : f.taut n = true := by
  -- >>> GAP g4 (capstone): every row of `assignments n` has `n` entries
  unfold Formula.taut
  have key : ∀ rows : List (List Bool), (∀ v ∈ rows, f.evalB v = true) →
      rows.foldr (fun v acc => f.evalB v && acc) true = true := by
    intro rows
    induction rows with
    | nil => simp
    | cons w ws ih =>
      intro hr
      simp only [List.foldr_cons, Bool.and_eq_true]
      exact ⟨hr w (by simp), ih fun v hv => hr v (by simp [hv])⟩
  exact key _ fun v hv => h v (length_of_mem_assignments n v hv)
  -- <<< GAP g4

/-! ## Witnesses: each theorem with a hypothesis, applied -/

/-- Peirce's law for any two propositions, proved by the decider: reflection by hand. -/
theorem peirce_by_hand (p q : Prop) : ((p → q) → p) → p := by
  apply sound [p, q] peirceF
  -- >>> GAP g5 (capstone): the decider's answer for two atoms
  rfl
  -- <<< GAP g5

/-- One law of De Morgan for any two propositions, proved by the decider. -/
theorem deMorgan_by_hand (p q : Prop) : ¬ (p ∧ q) ↔ ¬ p ∨ ¬ q := by
  apply sound [p, q] deMorganF
  -- >>> GAP g6 (capstone): the decider's answer for two atoms
  rfl
  -- <<< GAP g6

/-- Excluded middle is a tautology, by completeness: the hypothesis is about every row of length
one, not about the decider. -/
theorem em_complete : emF.taut 1 = true := by
  apply complete 1 emF
  -- >>> GAP g7 (capstone): every row with one entry makes `emF` true
  intro v hv
  cases v with
  | nil => simp at hv
  | cons b w =>
    cases w with
    | nil => cases b <;> rfl
    | cons c w => simp at hv
  -- <<< GAP g7

end Decider
