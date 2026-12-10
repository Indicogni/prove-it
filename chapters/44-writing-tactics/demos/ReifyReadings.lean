-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# ReifyReadings
The development of `examples/DecideProp.lean`, copied, followed by goals that test how `reify`
reads a statement: a proposition written twice, atoms that are applications, a real `∀`, and a
goal after `intro`. Which atom list and which formula does each proof hand to the kernel?
-/
namespace ReifyReadings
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

/-- `decide_prop`: prove a goal built from `∧` and `→` by reflection. -/
elab "decide_prop" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← goal.getType
  let (f, atoms) ← (reify target).run #[]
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
    throwError m!"decide_prop: the formula read from this goal (only ∧ and → are taken apart) is false for some truth values of its atoms:{indentExpr target}\natoms: {atoms.toList}"

/-! ## Readings -/

/-- The hook's statement. What does the Infoview show just before `decide_prop` runs? -/
theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by
  decide_prop -- @at r1

/-- `q` comes first and appears twice. -/
theorem twice (p q : Prop) : q ∧ p → p ∧ q ∧ q := by
  decide_prop

/-- Atoms that are applications, not variables. -/
theorem app_atoms (n : Nat) : n = 1 ∧ n = 2 → n = 2 ∧ n = 1 := by
  decide_prop

/-- A real `∀` on both sides of an arrow. -/
theorem forall_atom : (∀ x : Nat, x = x) → (∀ x : Nat, x = x) := by
  decide_prop

-- The terms `decide_prop` built.
set_option format.width 100 in
/--
info: theorem ReifyReadings.twice : ∀ (p q : Prop), q ∧ p → p ∧ q ∧ q :=
fun p q =>
  sound [q, p]
    (((Formula.atom 0).and (Formula.atom 1)).imp ((Formula.atom 1).and ((Formula.atom 0).and (Formula.atom 0))))
    (Eq.refl true)
-/
#guard_msgs in
#print twice

set_option format.width 100 in
/--
info: theorem ReifyReadings.app_atoms : ∀ (n : Nat), n = 1 ∧ n = 2 → n = 2 ∧ n = 1 :=
fun n =>
  sound [n = 1, n = 2] (((Formula.atom 0).and (Formula.atom 1)).imp ((Formula.atom 1).and (Formula.atom 0)))
    (Eq.refl true)
-/
#guard_msgs in
#print app_atoms

set_option format.width 100 in
/--
info: theorem ReifyReadings.forall_atom : (∀ (x : Nat), x = x) → ∀ (x : Nat), x = x :=
sound [∀ (x : Nat), x = x] ((Formula.atom 0).imp (Formula.atom 0)) (Eq.refl true)
-/
#guard_msgs in
#print forall_atom

-- How many rows does `taut` check for one atom, and for three?
#eval (assignments 1).length -- @at rows1
#eval (assignments 3).length -- @at rows3

-- The swap again, with the hypothesis introduced first.
/--
error: decide_prop: the formula read from this goal (only ∧ and → are taken apart) is false for some truth values of its atoms:
  q ∧ p
atoms: [q, p]
-/
#guard_msgs in
example (p q : Prop) : p ∧ q → q ∧ p := by
  intro h
  decide_prop

-- The reader run from a table that already holds one atom, `True`: which index does `False` get?
/-- info: formula: (Formula.atom 1).imp (Formula.atom 0), table: [True, False] -/
#guard_msgs in
#eval show MetaM Unit from do
  let goal ← mkArrow (mkConst ``False) (mkConst ``True)
  let (f, atoms) ← (reify goal).run #[mkConst ``True]
  logInfo m!"formula: {toExpr f}, table: {atoms.toList}"

/-! ## A real `∀` or an arrow? -/

/-- A real `∀`: its body uses the bound variable. -/
def allSelf : Prop := ∀ n : Nat, n = n

/-- An arrow: its body does not. -/
def trueToFalse : Prop := True → False

/-- Report the body of a `∀` or an arrow, and whether a `bvar` in it points outside it. -/
def bodyReport (e : Expr) : MetaM Unit :=
  match e with
  | Expr.forallE _ _ b _ => logInfo m!"body: {b}; loose bvar: {b.hasLooseBVars}"
  | _ => logInfo m!"not a ∀"

-- Both statements are `forallE` nodes. Which body mentions the binder?
/--
info: body: #0 = #0; loose bvar: true
---
info: body: False; loose bvar: false
-/
#guard_msgs in
#eval show MetaM Unit from do
  bodyReport (← getConstInfo ``allSelf).value!
  bodyReport (← getConstInfo ``trueToFalse).value!

end ReifyReadings
