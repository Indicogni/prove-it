-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# CertificateChecker
Lesson 23-03: the library function that checks a SAT solver's certificate, and the theorem that
says what a `true` answer from it is worth. Read the theorem as a sentence: if the checker accepts
the certificate `c` for the bit-level problem `bv`, then what?
-/
namespace CertificateChecker

open Std.Tactic.BVDecide

/-- info: Std.Tactic.BVDecide.Reflect.verifyBVExpr (bv : BVLogicalExpr) (cert : String) : Bool -/
#guard_msgs in
#check Reflect.verifyBVExpr

/--
info: Std.Tactic.BVDecide.Reflect.unsat_of_verifyBVExpr_eq_true (bv : BVLogicalExpr) (c : String)
  (h : Reflect.verifyBVExpr bv c = true) : bv.Unsat
-/
#guard_msgs in
#check Reflect.unsat_of_verifyBVExpr_eq_true

/--
info: def Std.Tactic.BVDecide.BVLogicalExpr.Unsat : BVLogicalExpr → Prop :=
fun x => ∀ (f : BVExpr.Assignment), BVLogicalExpr.eval f x = false
-/
#guard_msgs in
#print BVLogicalExpr.Unsat

-- Evaluating the formula, as data, at one assignment of values to its variables.
/--
info: Std.Tactic.BVDecide.BVLogicalExpr.eval (assign : BVExpr.Assignment) (expr : BVLogicalExpr) : Bool
-/
#guard_msgs in
#check BVLogicalExpr.eval

-- The last step of a `bv_decide` proof: a `Bool` cannot be both `true` and `false`.
/--
info: Std.Tactic.BVDecide.Reflect.Bool.false_of_eq_true_of_eq_false {x : Bool} (h₁ : x = true) (h₂ : x = false) : False
-/
#guard_msgs in
#check Reflect.Bool.false_of_eq_true_of_eq_false

end CertificateChecker
