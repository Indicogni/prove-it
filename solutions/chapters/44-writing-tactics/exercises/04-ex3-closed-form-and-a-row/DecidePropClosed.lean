-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# DecidePropClosed
Stretch exercise for lesson 44-04. The file supplies the reflection development of the
lesson: the formula type, its two readings, the decider `Formula.taut`, the soundness theorem
`sound`, and the reader `reify` with its atom table. What is missing is the tactic that joins
them, and this time it must prove the hook as the chapter first wrote it, one closed statement
whose `∀`s bind the propositions. When it refuses a goal, can its message name a row of the truth
table in which the formula is false?
-/
namespace DecidePropClosed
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

/-! ## A row that refutes -/

/-- A row of the truth table for the first `n` atoms in which `f` is false, or `none` if `f` is
true in every row. -/
def Formula.falsifier (n : Nat) (f : Formula) : Option (List Bool) :=
  -- >>> GAP s1 (stretch): a row in which `f` is false, if there is one.
  (assignments n).foldr (fun v rest => if f.evalB v then rest else some v) none
  -- <<< GAP s1

/-! ## The tactic -/

-- >>> GAP helpers (stretch): definitions of your own, if you want them.
/-- Introduce the leading binders whose type is `Prop`, at most `fuel` of them. -/
def introProps (fuel : Nat) (goal : MVarId) : MetaM MVarId :=
  match fuel with
  | 0 => pure goal
  | fuel + 1 => goal.withContext do
    match ← goal.getType with
    | Expr.forallE n (Expr.sort Level.zero) _ _ =>
      let (_, next) ← goal.intro n
      introProps fuel next
    | _ => pure goal
-- <<< GAP helpers

-- >>> GAP s2 (stretch): the tactic `decide_prop`, for closed statements too.
elab "decide_prop" : tactic => withMainContext do
  let goal ← introProps 64 (← getMainGoal)
  replaceMainGoal [goal]
  goal.withContext do
    let target ← goal.getType
    let (f, atoms) ← (reify target).run #[]
    match f.falsifier atoms.size with
    | some row =>
      throwError m!"decide_prop: the formula read is false when the atoms {atoms.toList} have the truth values {row}:{indentExpr target}"
    | none =>
      let env ← mkListLit (Expr.sort Level.zero) atoms.toList
      let proof := mkApp3 (mkConst ``sound) env (toExpr f) (← mkEqRefl (toExpr true))
      check proof
      if ← isDefEq (← inferType proof) target then
        goal.assign proof
        replaceMainGoal []
      else
        throwError m!"decide_prop: the formula read does not match the goal:{indentExpr target}"
-- <<< GAP s2

/-! ## Your tactic at work -/

/-- The hook, as the chapter first wrote it: one closed statement. -/
theorem and_swap : ∀ p q : Prop, p ∧ q → q ∧ p := by
  -- >>> GAP g1 (stretch): your tactic.
  decide_prop
  -- <<< GAP g1

/-- A chain of four atoms, closed. -/
theorem chain : ∀ p q r s : Prop, (p → q) → (q → r) → (r → s) → p → s := by
  -- >>> GAP g2 (stretch): your tactic.
  decide_prop
  -- <<< GAP g2

end DecidePropClosed
