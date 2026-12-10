-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# TermCards
Lesson 44-02: the `#check` card of each library name the lesson introduces (AUTHORING §3.7 rule
6). Read each signature as a sentence: what does the function take, and in which monad does it
run?
-/
namespace TermCards
open Lean Meta Elab Term

/-- info: Lean.Meta.whnf : Expr → MetaM Expr -/
#guard_msgs in
#check whnf

/-- info: Lean.Meta.inferType : Expr → MetaM Expr -/
#guard_msgs in
#check inferType

/-- info: Lean.Meta.isDefEq (t s : Expr) : MetaM Bool -/
#guard_msgs in
#check isDefEq

/-- info: Lean.Meta.mkAppM (constName : Name) (xs : Array Expr) : MetaM Expr -/
#guard_msgs in
#check mkAppM

set_option format.width 100 in
/--
info: Lean.Elab.Term.elabTerm (stx : Syntax) (expectedType? : Option Expr) (catchExPostpone implicitLambda : Bool := true) :
  TermElabM Expr
-/
#guard_msgs in
#check elabTerm

/-- info: Lean.throwError {m : Type → Type} {α : Type} [Monad m] [MonadError m] (msg : MessageData) : m α -/
#guard_msgs in
#check Lean.throwError

/-- info: Lean.indentExpr (e : Expr) : MessageData -/
#guard_msgs in
#check indentExpr

/-- info: Lean.Syntax : Type -/
#guard_msgs in
#check Syntax

/-- info: Lean.mkNatLit (n : Nat) : Expr -/
#guard_msgs in
#check mkNatLit

/-- info: Lean.mkApp (f a : Expr) : Expr -/
#guard_msgs in
#check mkApp

/-- info: Lean.Expr.getArg! (e : Expr) (i : Nat) (n : Nat := e.getAppNumArgs) : Expr -/
#guard_msgs in
#check Expr.getArg!

-- `getArg!` on `True ∧ False`, which is `And True False`: arguments count from 0.
/--
info: argument 0 of True ∧ False: True
---
info: argument 1 of True ∧ False: False
-/
#guard_msgs in
#eval show MetaM Unit from do
  let t := mkApp2 (mkConst ``And) (mkConst ``True) (mkConst ``False)
  logInfo m!"argument 0 of {t}: {t.getArg! 0}"
  logInfo m!"argument 1 of {t}: {t.getArg! 1}"

/-- info: And.left {a b : Prop} (self : a ∧ b) : a -/
#guard_msgs in
#check And.left

/-- info: And.right {a b : Prop} (self : a ∧ b) : b -/
#guard_msgs in
#check And.right

/-- info: True.intro : True -/
#guard_msgs in
#check True.intro

end TermCards
