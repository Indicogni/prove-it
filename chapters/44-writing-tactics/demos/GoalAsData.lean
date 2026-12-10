-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# GoalAsData
A statement, to Lean's own programs, is a value of type `Expr`. This file asks Lean for the value
behind the hook's statement and prints it three ways: as you would write it, as the raw
constructors, and as a tree. Which constructor holds the `∧`, and what do the numbers in
`bvar` count?
-/
namespace GoalAsData
open Lean Meta Elab Tactic

set_option linter.unusedVariables false in
/-- The hook's statement, kept as a definition so that a program can look it up by name. The
hypothesis is named `h` so that the printouts can show its name; the statement never uses it. -/
def swapGoal : Prop := ∀ (p q : Prop) (h : p ∧ q), q ∧ p

-- The ways to build an `Expr`.
/--
info: inductive Lean.Expr : Type
number of parameters: 0
constructors:
Lean.Expr.bvar : Nat → Expr
Lean.Expr.fvar : FVarId → Expr
Lean.Expr.mvar : MVarId → Expr
Lean.Expr.sort : Level → Expr
Lean.Expr.const : Name → List Level → Expr
Lean.Expr.app : Expr → Expr → Expr
Lean.Expr.lam : Name → Expr → Expr → BinderInfo → Expr
Lean.Expr.forallE : Name → Expr → Expr → BinderInfo → Expr
Lean.Expr.letE : Name → Expr → Expr → Expr → Bool → Expr
Lean.Expr.lit : Literal → Expr
Lean.Expr.mdata : MData → Expr → Expr
Lean.Expr.proj : Name → Nat → Expr → Expr
-/
#guard_msgs in
#print Lean.Expr

-- The statement as Lean displays it.
/-- info: ∀ (p q : Prop), p ∧ q → q ∧ p -/
#guard_msgs in
#eval show MetaM Unit from do
  let info ← getConstInfo ``swapGoal
  logInfo m!"{info.value!}"

-- The same value, constructor by constructor.
set_option format.width 100 in
/--
info: Lean.Expr.forallE
  `p
  (Lean.Expr.sort (Lean.Level.zero))
  (Lean.Expr.forallE
    `q
    (Lean.Expr.sort (Lean.Level.zero))
    (Lean.Expr.forallE
      `h
      (Lean.Expr.app (Lean.Expr.app (Lean.Expr.const `And []) (Lean.Expr.bvar 1)) (Lean.Expr.bvar 0))
      (Lean.Expr.app (Lean.Expr.app (Lean.Expr.const `And []) (Lean.Expr.bvar 1)) (Lean.Expr.bvar 2))
      (Lean.BinderInfo.default))
    (Lean.BinderInfo.default))
  (Lean.BinderInfo.default)
-/
#guard_msgs in
#eval show MetaM Unit from do
  let info ← getConstInfo ``swapGoal
  logInfo m!"{repr info.value!}"

/-- One line per node: the constructor and its data, children indented below it. -/
def showTree : Expr → String → String
  | Expr.forallE n t b _, pad =>
    pad ++ "forallE " ++ toString n ++ "\n" ++ showTree t (pad ++ "  ") ++ showTree b (pad ++ "  ")
  | Expr.app f a, pad => pad ++ "app\n" ++ showTree f (pad ++ "  ") ++ showTree a (pad ++ "  ")
  | Expr.const n _, pad => pad ++ "const " ++ toString n ++ "\n"
  | Expr.bvar i, pad => pad ++ "bvar " ++ toString i ++ "\n"
  | Expr.sort _, pad => pad ++ "sort\n"
  | _, pad => pad ++ "other\n"

-- The tree.
/--
info: forallE p
  sort
  forallE q
    sort
    forallE h
      app
        app
          const And
          bvar 1
        bvar 0
      app
        app
          const And
          bvar 1
        bvar 2
-/
#guard_msgs in
#eval show MetaM Unit from do
  let info ← getConstInfo ``swapGoal
  logInfo (showTree info.value! "")

-- A value built by hand from constructors: is it a statement Lean can display?
/-- info: True ∧ False -/
#guard_msgs in
#eval show MetaM Unit from do
  let e := mkApp2 (mkConst ``And) (mkConst ``True) (mkConst ``False)
  logInfo m!"{e}"

/-- How many `∧` does a value hold? A function on `Expr` written by recursion, like any other. -/
def countAnds : Expr → Nat
  | Expr.app f a => (if f.isAppOfArity ``And 1 then 1 else 0) + countAnds f + countAnds a
  | Expr.forallE _ t b _ => countAnds t + countAnds b
  | _ => 0

-- The count for the hook's statement.
/-- info: 2 -/
#guard_msgs in
#eval show MetaM Unit from do
  let info ← getConstInfo ``swapGoal
  logInfo m!"{countAnds info.value!}"

end GoalAsData
