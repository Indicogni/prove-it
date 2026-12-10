-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# Taut
Reflect capstone, part `tactic`. The decider of part `decider`, supplied, and its soundness theorem,
which you prove again here because the files do not import each other. What is missing is the
tactic `taut`: it reads a goal built from `∧`, `∨`, `¬`, `→`, `↔`, `True` and `False` as a
`Formula` over a table of atoms, closes it with `sound` when the formula is a tautology, and
otherwise refuses with a message that names a row of the truth table in which the formula is
false. Can it close a goal with a dozen atoms inside the heartbeat budget, and never close a goal
that can be false?
-/
namespace Taut
open Lean Meta Elab Tactic

/-! ## The decider of part `decider` -/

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
  deriving Repr, DecidableEq, ToExpr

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

/-- The formula's truth value when atom `i` has the value `v.getD i false`. -/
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

/-- Every list of `n` truth values: the rows of the truth table for `n` atoms. -/
def assignments : Nat → List (List Bool)
  | 0 => [[]]
  | n + 1 => (assignments n).flatMap fun v => [true :: v, false :: v]

/-- `true` when the formula is `true` in every row of the table for `n` atoms. -/
def Formula.taut (n : Nat) (f : Formula) : Bool :=
  (assignments n).all fun v => f.evalB v

/-- The first row of the table for `n` atoms in which the formula is `false`, or `none` when there
is no such row. -/
def Formula.falsifier (n : Nat) (f : Formula) : Option (List Bool) :=
  (assignments n).find? fun v => !f.evalB v

-- >>> GAP helpers (optional): your lemmas for `sound`, and the reader your tactic uses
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

/-- The truth-value reading agrees with the meaning, for every formula. -/
theorem eval_iff (env : List Prop) :
    ∀ f : Formula,
      f.evalB (env.map fun p => @decide p (Classical.propDecidable p)) = true ↔ f.eval env := by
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

/-- Every list of truth values is a row of the table for its length. -/
theorem mem_assignments : ∀ v : List Bool, v ∈ assignments v.length := by
  intro v
  induction v with
  | nil => simp [assignments]
  | cons b v ih =>
    simp only [assignments, List.length_cons, List.mem_flatMap]
    exact ⟨v, ih, by cases b <;> simp⟩

/-- Introduce the leading binders whose type is `Prop`, at most `fuel` of them. -/
def introProps (fuel : Nat) (goal : MVarId) : MetaM MVarId :=
  match fuel with
  | 0 => pure goal
  | fuel + 1 => goal.withContext do
    match ← whnfR (← goal.getType) with
    | Expr.forallE n (Expr.sort Level.zero) _ _ =>
      let (_, next) ← goal.intro n
      introProps fuel next
    | _ => pure goal

/-- The index of `e` in the table of atoms seen so far, adding it if it is new. -/
def atomIndex (e : Expr) : StateT (Array Expr) MetaM Nat := do
  let atoms ← get
  match ← atoms.findIdxM? (fun a => isDefEq a e) with
  | some i => return i
  | none =>
    set (atoms.push e)
    return atoms.size

/-- Read a proposition as a `Formula`: the connectives are taken apart, anything else is an atom.
An arrow is an implication only when its domain is a proposition and its body does not mention
the bound variable; any other `∀` is one atom. -/
def reify : Expr → StateT (Array Expr) MetaM Formula
  | Expr.const ``True _ => pure Formula.tru
  | Expr.const ``False _ => pure Formula.fls
  | Expr.app (Expr.const ``Not _) a => do
    return Formula.not (← reify a)
  | Expr.app (Expr.app (Expr.const ``And _) a) b => do
    return Formula.and (← reify a) (← reify b)
  | Expr.app (Expr.app (Expr.const ``Or _) a) b => do
    return Formula.or (← reify a) (← reify b)
  | Expr.app (Expr.app (Expr.const ``Iff _) a) b => do
    return Formula.iff (← reify a) (← reify b)
  | Expr.forallE n a b bi => do
    if !b.hasLooseBVars && (← isProp a) then
      return Formula.imp (← reify a) (← reify b)
    else
      return Formula.atom (← atomIndex (Expr.forallE n a b bi))
  | e => do return Formula.atom (← atomIndex e)

/-- A row of the truth table, written against the atoms it gives values to: `p := true, q := false`. -/
def showRow (atoms : List Expr) (row : List Bool) : MessageData :=
  MessageData.joinSep ((atoms.zip row).map fun (a, b) => m!"{a} := {b}") ", "
-- <<< GAP helpers

/-! ## Soundness, from part `decider` -/

/-- Soundness: when the decider says `true` for as many atoms as there are propositions, the
formula holds for those propositions. -/
theorem sound (env : List Prop) (f : Formula) (h : f.taut env.length = true) : f.eval env := by
  -- >>> GAP g1 (capstone): your proof from part `decider`
  rw [← eval_iff]
  unfold Formula.taut at h
  rw [List.all_eq_true] at h
  apply h
  have hlen := mem_assignments (env.map fun p => @decide p (Classical.propDecidable p))
  rwa [List.length_map] at hlen
  -- <<< GAP g1

/-! ## The tactic -/

-- >>> GAP s1 (capstone): the tactic `taut`
elab "taut" : tactic => withMainContext do
  let goal ← introProps 64 (← getMainGoal)
  replaceMainGoal [goal]
  goal.withContext do
    let target ← instantiateMVars (← goal.getType)
    let (f, atoms) ← (reify target).run #[]
    match f.falsifier atoms.size with
    | some row =>
      throwError m!"taut: not a tautology; it is false when {showRow atoms.toList row}:{indentExpr target}"
    | none =>
      let env ← mkListLit (Expr.sort Level.zero) atoms.toList
      -- the meaning of the formula read must be the goal; the kernel then runs the decider
      if ← isDefEq (mkApp2 (mkConst ``Formula.eval) env (toExpr f)) target then
        -- the decider's answer, recorded once, the way `native_decide` records a compiled run
        let aux ← mkAuxDeclName `taut_run
        let claim ← mkEq (mkApp2 (mkConst ``Formula.taut) (toExpr atoms.size) (toExpr f)) (toExpr true)
        addDecl (Declaration.axiomDecl { name := aux, levelParams := [], type := claim, isUnsafe := false })
        goal.assign (mkApp3 (mkConst ``sound) env (toExpr f) (mkConst aux))
        replaceMainGoal []
      else
        throwError m!"taut: the formula read does not unfold to the goal:{indentExpr target}"
-- <<< GAP s1

/-! ## Your tactic at work -/

/-- Excluded middle. -/
theorem em (p : Prop) : p ∨ ¬ p := by
  -- >>> GAP g2 (capstone): your tactic
  taut
  -- <<< GAP g2

/-- A law of De Morgan, as an equivalence. -/
theorem de_morgan (p q : Prop) : ¬ (p ∨ q) ↔ ¬ p ∧ ¬ q := by
  -- >>> GAP g3 (capstone): your tactic
  taut
  -- <<< GAP g3

/-- `↔` chains. -/
theorem iff_chain (p q r : Prop) : (p ↔ q) → (q ↔ r) → (p ↔ r) := by
  -- >>> GAP g4 (capstone): your tactic
  taut
  -- <<< GAP g4

/-- The contrapositive, as one closed statement: the tactic introduces the propositions. -/
theorem contrapositive : ∀ p q : Prop, (p → q) ↔ (¬ q → ¬ p) := by
  -- >>> GAP g5 (capstone): your tactic
  taut
  -- <<< GAP g5

/-- The two constants. -/
theorem constants : True ∧ ¬ False := by
  -- >>> GAP g6 (capstone): your tactic
  taut
  -- <<< GAP g6

/-- Atoms that are not variables: an inequality and its negation. -/
theorem le_or_not (x y : Nat) : x ≤ y ∨ ¬ x ≤ y := by
  -- >>> GAP g7 (capstone): your tactic
  taut
  -- <<< GAP g7

end Taut
