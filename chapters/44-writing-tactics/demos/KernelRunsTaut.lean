-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# KernelRunsTaut
The development of `examples/DecideProp.lean`, copied, and a tactic `trust_taut` that builds the
same term as `decide_prop` without running the decider first. On a tautology nothing changes. On
`p → q`, which is false when `p` is true and `q` is false, the tactic builds the term all the
same. Does Lean accept it? If not, who refuses it, and what did they compute?
-/
namespace KernelRunsTaut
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

/-! ## Reflection by hand -/

/-- The hook's statement: the formula `(0 ∧ 1) → (1 ∧ 0)` with atoms `p` and `q`. -/
theorem and_swap_by_hand (p q : Prop) : p ∧ q → q ∧ p :=
  sound [p, q]
    (Formula.imp (Formula.and (Formula.atom 0) (Formula.atom 1))
      (Formula.and (Formula.atom 1) (Formula.atom 0)))
    rfl

/-! ## The tactic -/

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


/-! ## A tactic that skips the decider -/

/-- `decide_prop` without the run of `Formula.taut`: it always builds `sound env f (Eq.refl true)`. -/
elab "trust_taut" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← goal.getType
  let (f, atoms) ← (reify target).run #[]
  let env ← mkListLit (Expr.sort Level.zero) atoms.toList
  goal.assign (mkApp3 (mkConst ``sound) env (toExpr f) (← mkEqRefl (toExpr true)))
  replaceMainGoal []

/-- A tautology: the same term as `decide_prop` builds. -/
theorem swap_ok (p q : Prop) : p ∧ q → q ∧ p := by
  trust_taut

-- Not a tautology: the tactic builds the term anyway.
set_option format.width 100 in
/--
error: (kernel) application type mismatch
  sound [p, q] ((Formula.atom 0).imp (Formula.atom 1)) (Eq.refl true)
argument has type
  true = true
but function has type
  Formula.taut [p, q].length ((Formula.atom 0).imp (Formula.atom 1)) = true →
    Formula.eval [p, q] ((Formula.atom 0).imp (Formula.atom 1))
-/
#guard_msgs in
theorem claim (p q : Prop) : p → q := by
  trust_taut

end KernelRunsTaut
