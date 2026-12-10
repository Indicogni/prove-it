-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# ReflectAxioms
The development of `examples/DecideProp.lean`, copied, followed by questions to Lean about the
proofs `decide_prop` builds. How big is the term it leaves for the kernel? Which axioms does it
rest on, for a statement that has a proof with none? And what does it say when the goal is not
a tautology?
-/
namespace ReflectAxioms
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

/-- The hook, answered. -/
theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by
  decide_prop

/-- Peirce's law. Which axioms will this proof rest on? -/
theorem peirce (p q : Prop) : ((p → q) → p) → p := by
  decide_prop

/-- A chain of four atoms. -/
theorem chain (p q r s : Prop) : (p → q) → (q → r) → (r → s) → p → s := by
  decide_prop

/-! ## Questions about the proofs -/

-- The soundness theorem: what does it ask for, and what does it give?
/--
info: ReflectAxioms.sound (env : List Prop) (f : Formula) (h : Formula.taut env.length f = true) : Formula.eval env f
-/
#guard_msgs in
#check sound

-- A goal whose first atom is a type, not a proposition. Which step of the tactic stops it?
/--
error: Application type mismatch: The argument
  Nat
has type
  Type
of sort `Type 1` but is expected to have type
  Prop
of sort `Type` in the application
  List.cons Nat
-/
#guard_msgs in
example : Nat → True → True := by
  decide_prop

/-- The same chain, proved by a term written by hand. -/
theorem chain_by_hand (p q r s : Prop) : (p → q) → (q → r) → (r → s) → p → s :=
  fun hpq hqr hrs hp => hrs (hqr (hpq hp))

-- The term `decide_prop` built for the chain.
set_option format.width 100 in
/--
info: theorem ReflectAxioms.chain : ∀ (p q r s : Prop), (p → q) → (q → r) → (r → s) → p → s :=
fun p q r s =>
  sound [p, q, r, s]
    (((Formula.atom 0).imp (Formula.atom 1)).imp
      (((Formula.atom 1).imp (Formula.atom 2)).imp
        (((Formula.atom 2).imp (Formula.atom 3)).imp ((Formula.atom 0).imp (Formula.atom 3)))))
    (Eq.refl true)
-/
#guard_msgs in
#print chain

-- The term written by hand.
set_option format.width 100 in
/--
info: theorem ReflectAxioms.chain_by_hand : ∀ (p q r s : Prop), (p → q) → (q → r) → (r → s) → p → s :=
fun p q r s hpq hqr hrs hp => hrs (hqr (hpq hp))
-/
#guard_msgs in
#print chain_by_hand

-- What each proof rests on.
/-- info: 'ReflectAxioms.and_swap' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms and_swap

/-- info: 'ReflectAxioms.chain_by_hand' does not depend on any axioms -/
#guard_msgs in
#print axioms chain_by_hand

-- How many rows of the truth table does `taut` check for two atoms, and for four?
#eval (assignments 2).length -- @at rows2
#eval (assignments 4).length -- @at rows4

-- A goal that is not a tautology.
/--
error: decide_prop: the formula read from this goal (only ∧ and → are taken apart) is false for some truth values of its atoms:
  p → q
atoms: [p, q]
-/
#guard_msgs in
example (p q : Prop) : p → q := by
  decide_prop

/-! ## Truth tables -/

/-- The formulas of the swap, of `p → q` and of Peirce's law. -/
def swapF : Formula :=
  Formula.imp (Formula.and (Formula.atom 0) (Formula.atom 1)) (Formula.and (Formula.atom 1) (Formula.atom 0))
def impF : Formula := Formula.imp (Formula.atom 0) (Formula.atom 1)
def peirceF : Formula :=
  Formula.imp (Formula.imp (Formula.imp (Formula.atom 0) (Formula.atom 1)) (Formula.atom 0)) (Formula.atom 0)

-- Each row: the truth values of atoms 0 and 1, then the value of the formula in that row.
/-- info: [([true, true], true), ([false, true], true), ([true, false], true), ([false, false], true)] -/
#guard_msgs in
#eval (assignments 2).map fun v => (v, swapF.evalB v)

/-- info: [([true, true], true), ([false, true], true), ([true, false], false), ([false, false], true)] -/
#guard_msgs in
#eval (assignments 2).map fun v => (v, impF.evalB v)

/-- info: [([true, true], true), ([false, true], true), ([true, false], true), ([false, false], true)] -/
#guard_msgs in
#eval (assignments 2).map fun v => (v, peirceF.evalB v)

-- The same two tables one row at a time, in the order a truth table is usually written:
-- `p` true then false, and for each, `q` true then false.
#eval impF.evalB [true, true] -- @at imp_tt
#eval impF.evalB [true, false] -- @at imp_tf
#eval impF.evalB [false, true] -- @at imp_ft
#eval impF.evalB [false, false] -- @at imp_ff
#eval peirceF.evalB [true, true] -- @at peirce_tt
#eval peirceF.evalB [true, false] -- @at peirce_tf
#eval peirceF.evalB [false, true] -- @at peirce_ft
#eval peirceF.evalB [false, false] -- @at peirce_ff

/-! ## What the reader takes apart -/

-- `∨` is not taken apart: `p ∨ q` is one atom, written twice.
#guard_msgs in
theorem or_same (p q : Prop) : p ∨ q → p ∨ q := by
  decide_prop

-- A true statement whose `∨` the reader cannot see into.
/--
error: decide_prop: the formula read from this goal (only ∧ and → are taken apart) is false for some truth values of its atoms:
  p → p ∨ q
atoms: [p, p ∨ q]
-/
#guard_msgs in
example (p q : Prop) : p → p ∨ q := by
  decide_prop

-- Excluded middle, a classical tautology, read as a single atom.
/--
error: decide_prop: the formula read from this goal (only ∧ and → are taken apart) is false for some truth values of its atoms:
  p ∨ ¬p
atoms: [p ∨ ¬p]
-/
#guard_msgs in
example (p : Prop) : p ∨ ¬p := by
  decide_prop

-- The hook written as one closed statement: its outer `∀` binds `p` and `q`.
/--
error: decide_prop: the formula read from this goal (only ∧ and → are taken apart) is false for some truth values of its atoms:
  ∀ (p q : Prop), p ∧ q → q ∧ p
atoms: [∀ (p q : Prop), p ∧ q → q ∧ p]
-/
#guard_msgs in
example : ∀ p q : Prop, p ∧ q → q ∧ p := by
  decide_prop

end ReflectAxioms
