-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# InspectTerms
Four questions a program can ask about an `Expr` inside `MetaM`: what does it unfold to at the
head (`whnf`), what is its type (`inferType`), is it the same as another one up to unfolding
(`isDefEq`), and how do you build an application with its hidden arguments filled in
(`mkAppM`)? Predict each answer before reading it.
-/
namespace InspectTerms
open Lean Meta Elab Tactic

set_option linter.unusedVariables false in
/-- The hook's statement, as in `GoalAsData`. -/
def swapGoal : Prop := ∀ (p q : Prop) (h : p ∧ q), q ∧ p

-- `whnf` on a name that a definition stands for.
/-- info: ∀ (p q : Prop), p ∧ q → q ∧ p -/
#guard_msgs in
#eval show MetaM Unit from do
  logInfo m!"{← whnf (mkConst ``swapGoal)}"

-- `whnf` on a negation.
/-- info: True → False -/
#guard_msgs in
#eval show MetaM Unit from do
  logInfo m!"{← whnf (mkApp (mkConst ``Not) (mkConst ``True))}"

-- The type of a proof is the statement it proves.
/-- info: True -/
#guard_msgs in
#eval show MetaM Unit from do
  logInfo m!"{← inferType (mkConst ``True.intro)}"

-- Three questions to `isDefEq`, with `n` a natural number in the local context.
/--
info: 2 + 2 =?= 4: true
---
info: n + 0 =?= n: true
---
info: 0 + n =?= n: false
-/
#guard_msgs in
#eval show MetaM Unit from do
  let two ← mkAppM ``HAdd.hAdd #[mkNatLit 2, mkNatLit 2]
  logInfo m!"{two} =?= 4: {← isDefEq two (mkNatLit 4)}"
  withLocalDeclD `n (mkConst ``Nat) fun n => do
    let right ← mkAppM ``HAdd.hAdd #[n, mkNatLit 0]
    let left ← mkAppM ``HAdd.hAdd #[mkNatLit 0, n]
    logInfo m!"{right} =?= {n}: {← isDefEq right n}"
    logInfo m!"{left} =?= {n}: {← isDefEq left n}"

-- A proof of the hook's statement, built by a program: open the binders, take the two halves of
-- `h`, pair them the other way round, close the binders again.
/--
info: proof: fun p q h => ⟨h.right, h.left⟩
---
info: type: ∀ (p q : Prop), p ∧ q → q ∧ p
---
info: same as the statement: true
-/
#guard_msgs in
#eval show MetaM Unit from do
  let stmt := (← getConstInfo ``swapGoal).value!
  let proof ← forallTelescope stmt fun xs _body => do
    let h := xs[2]!
    let hp ← mkAppM ``And.left #[h]
    let hq ← mkAppM ``And.right #[h]
    mkLambdaFVars xs (← mkAppM ``And.intro #[hq, hp])
  logInfo m!"proof: {proof}"
  logInfo m!"type: {← inferType proof}"
  logInfo m!"same as the statement: {← isDefEq (← inferType proof) stmt}"

-- `mkAppM` with only one of the two explicit arguments `And.intro` needs.
/--
error: AppBuilder for `mkAppM`, result contains metavariables
  And.intro True.intro
-/
#guard_msgs in
#eval show MetaM Unit from do
  logInfo m!"{← mkAppM ``And.intro #[mkConst ``True.intro]}"

-- A quotation is syntax, not yet a term: it has no type until it is elaborated.
/--
info: syntax: fun (p✝ q✝ : Prop) (h✝ : p✝ ∧ q✝) => And.intro✝ h✝.2 h✝.1
---
info: term: fun p q h => ⟨h.right, h.left⟩
---
info: type: ∀ (p q : Prop), p ∧ q → q ∧ p
-/
#guard_msgs in
#eval show TermElabM Unit from do
  let stx ← `(fun (p q : Prop) (h : p ∧ q) => And.intro h.2 h.1)
  logInfo m!"syntax: {stx}"
  let e ← Term.elabTerm stx none
  logInfo m!"term: {e}"
  logInfo m!"type: {← inferType e}"

-- A numeral elaborated with no expected type, then with one.
/--
info: type of 3 with no expected type is a hole: true
---
info: isDefEq of that type with Nat: true
---
info: type of 3 now: Nat
---
info: type of 3 elaborated against Nat: Nat
-/
#guard_msgs in
#eval show TermElabM Unit from do
  let a ← Term.elabTerm (← `(3)) none
  let ty ← inferType a
  logInfo m!"type of 3 with no expected type is a hole: {ty.isMVar}"
  logInfo m!"isDefEq of that type with Nat: {← isDefEq ty (mkConst ``Nat)}"
  logInfo m!"type of 3 now: {← instantiateMVars ty}"
  let b ← Term.elabTerm (← `(3)) (some (mkConst ``Nat))
  logInfo m!"type of 3 elaborated against Nat: {← inferType b}"

end InspectTerms
