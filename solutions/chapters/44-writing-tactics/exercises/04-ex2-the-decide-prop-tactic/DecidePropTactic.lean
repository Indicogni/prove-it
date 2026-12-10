-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# DecidePropTactic
Core exercise (code lens) for lesson 44-04. The file supplies the reflection development of the
lesson: the formula type, its two readings, the decider `Formula.taut`, the soundness theorem
`sound`, and the reader `reify` with its atom table. What is missing is the tactic that joins
them. Can you write a `decide_prop` that reads the goal, runs the decider, and builds a proof
that the kernel accepts, that refuses a goal the decider says is false, and that, unlike the
lesson's version, names the term that is not a proposition when a goal or an atom is not one?
-/
namespace DecidePropTactic
open Lean Meta Elab Tactic

/-! ## The goal as data -/

/-- A statement built from numbered atoms with `∧` and `→`. -/
inductive Formula where
  | atom (i : Nat)
  | and (a b : Formula)
  | imp (a b : Formula)
  deriving Repr, ToExpr

/-- What a formula says, given a proposition for each atom (atoms past the end mean `False`). -/
def Formula.eval (env : List Prop) : Formula → Prop
  | Formula.atom i => env.getD i False
  | Formula.and a b => a.eval env ∧ b.eval env
  | Formula.imp a b => a.eval env → b.eval env

/-- The same reading with a truth value for each atom: a function that runs. -/
def Formula.evalB (v : List Bool) : Formula → Bool
  | Formula.atom i => v.getD i false
  | Formula.and a b => a.evalB v && b.evalB v
  | Formula.imp a b => !a.evalB v || b.evalB v

/-! ## The decider -/

/-- Every list of `n` truth values. -/
def assignments : Nat → List (List Bool)
  | 0 => [[]]
  | n + 1 => (assignments n).flatMap fun v => [true :: v, false :: v]

/-- Is the formula true under every assignment to its first `n` atoms? -/
def Formula.taut (n : Nat) (f : Formula) : Bool :=
  (assignments n).all fun v => f.evalB v

/-! ## Soundness: a `true` from the decider is a proof -/

/-- Reading each proposition as a truth value (classically) agrees with `eval` on atoms. -/
theorem getD_decide (env : List Prop) (i : Nat) :
    (env.map fun p => @decide p (Classical.propDecidable p)).getD i false = true ↔
      env.getD i False := by
  induction env generalizing i with
  | nil => simp
  | cons p ps ih =>
    cases i with
    | zero => simp
    | succ k => simpa using ih k

/-- ... and so on every formula. -/
theorem eval_iff (env : List Prop) :
    ∀ f : Formula,
      f.evalB (env.map fun p => @decide p (Classical.propDecidable p)) = true ↔ f.eval env
  | Formula.atom i => getD_decide env i
  | Formula.and a b => by
    simp only [Formula.evalB, Formula.eval, Bool.and_eq_true, eval_iff env a, eval_iff env b]
  | Formula.imp a b => by
    simp only [Formula.evalB, Formula.eval, Bool.or_eq_true, Bool.not_eq_true',
      ← eval_iff env a, ← eval_iff env b]
    cases a.evalB (env.map fun p => @decide p (Classical.propDecidable p)) <;> simp

/-- Every list of truth values is among the assignments of its length. -/
theorem mem_assignments : ∀ v : List Bool, v ∈ assignments v.length
  | [] => by simp [assignments]
  | b :: v => by
    simp only [assignments, List.length_cons, List.mem_flatMap]
    exact ⟨v, mem_assignments v, by cases b <;> simp⟩

/-- Soundness: if the decider says `true`, the formula holds for these propositions. -/
theorem sound (env : List Prop) (f : Formula) (h : f.taut env.length = true) : f.eval env := by
  rw [← eval_iff]
  unfold Formula.taut at h
  rw [List.all_eq_true] at h
  apply h
  have hlen := mem_assignments (env.map fun p => @decide p (Classical.propDecidable p))
  rwa [List.length_map] at hlen

/-! ## Reading a goal -/

/-- The index of `e` in the table of atoms seen so far, adding it if it is new. -/
def atomIndex (e : Expr) : StateT (Array Expr) MetaM Nat := do
  let atoms ← get
  match ← atoms.findIdxM? (fun a => isDefEq a e) with
  | some i => return i
  | none =>
    set (atoms.push e)
    return atoms.size

/-- Read a proposition built from `∧` and `→` as a `Formula`; anything else is an atom. -/
def reify : Expr → StateT (Array Expr) MetaM Formula
  | Expr.app (Expr.app (Expr.const ``And _) a) b => do
    return Formula.and (← reify a) (← reify b)
  | Expr.forallE n a b bi =>
    if b.hasLooseBVars then
      return Formula.atom (← atomIndex (Expr.forallE n a b bi))
    else
      return Formula.imp (← reify a) (← reify b)
  | e => return Formula.atom (← atomIndex e)

/-! ## The tactic -/

-- >>> GAP helpers (core): definitions of your own, if you want them.
/-- The first entry of the list that is not a proposition, if there is one. -/
def firstNonProp : List Expr → MetaM (Option Expr)
  | [] => pure none
  | a :: rest => do
    let ok ← isProp a
    if ok then
      firstNonProp rest
    else
      pure (some a)
-- <<< GAP helpers

-- >>> GAP s1 (core): the tactic `decide_prop`.
elab "decide_prop" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← goal.getType
  let isGoalProp ← isProp target
  if !isGoalProp then
    throwError m!"decide_prop: not a proposition:{indentExpr target}"
  let (f, atoms) ← (reify target).run #[]
  match ← firstNonProp atoms.toList with
  | some a => throwError m!"decide_prop: not a proposition:{indentExpr a}"
  | none =>
    if f.taut atoms.size then
      let env ← mkListLit (Expr.sort Level.zero) atoms.toList
      let proof := mkApp3 (mkConst ``sound) env (toExpr f) (← mkEqRefl (toExpr true))
      check proof
      if ← isDefEq (← inferType proof) target then
        goal.assign proof
        replaceMainGoal []
      else
        throwError m!"decide_prop: the formula read does not match the goal:{indentExpr target}"
    else
      throwError m!"decide_prop: the formula read is false for some truth values of its atoms:{indentExpr target}"
-- <<< GAP s1

/-! ## Your tactic at work -/

/-- The hook, with `p` and `q` as parameters. -/
theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by
  -- >>> GAP g1 (core): your tactic.
  decide_prop
  -- <<< GAP g1

/-- A chain of four atoms. -/
theorem chain (p q r s : Prop) : (p → q) → (q → r) → (r → s) → p → s := by
  -- >>> GAP g2 (core): your tactic.
  decide_prop
  -- <<< GAP g2

end DecidePropTactic
