-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# DefEqTable
Read-the-state item 44-02-st reads this file. More questions to `isDefEq`, `whnf` and `inferType`,
on terms lesson 44-02 did not try. Which answers would `rfl` agree with, and how far does `whnf`
unfold?
-/
namespace DefEqTable
open Lean Meta Elab Tactic

/-- A conjunction behind a name, as in `examples/SwapElab.lean`. -/
def Both (p q : Prop) : Prop := p ∧ q

-- A closed question, then two about a variable `n`.
/--
info: [1, 2].length =?= 2: true
---
info: 2 * n =?= n + n: false
---
info: n + 1 =?= n.succ: true
-/
#guard_msgs in
#eval show MetaM Unit from do
  let xs ← mkListLit (mkConst ``Nat) [mkNatLit 1, mkNatLit 2]
  let len ← mkAppM ``List.length #[xs]
  logInfo m!"{len} =?= 2: {← isDefEq len (mkNatLit 2)}"
  withLocalDeclD `n (mkConst ``Nat) fun n => do
    let twice ← mkAppM ``HMul.hMul #[mkNatLit 2, n]
    let sum ← mkAppM ``HAdd.hAdd #[n, n]
    logInfo m!"{twice} =?= {sum}: {← isDefEq twice sum}"
    let plusOne ← mkAppM ``HAdd.hAdd #[n, mkNatLit 1]
    let next := mkApp (mkConst ``Nat.succ) n
    logInfo m!"{plusOne} =?= {next}: {← isDefEq plusOne next}"

-- `whnf` on `Both p q`, and on its negation, with `p q : Prop` in the local context.
/--
info: whnf (Both p q): p ∧ q
---
info: whnf (¬Both p q): Both p q → False
-/
#guard_msgs in
#eval show MetaM Unit from do
  withLocalDeclD `p (mkSort Level.zero) fun p => do
    withLocalDeclD `q (mkSort Level.zero) fun q => do
      let both := mkApp2 (mkConst ``Both) p q
      logInfo m!"whnf ({both}): {← whnf both}"
      let notBoth := mkApp (mkConst ``Not) both
      logInfo m!"whnf ({notBoth}): {← whnf notBoth}"

-- The type of a function, built by a program: `fun n => n + 1`.
/-- info: fun n => n + 1 : Nat → Nat -/
#guard_msgs in
#eval show MetaM Unit from do
  let f ← withLocalDeclD `n (mkConst ``Nat) fun n => do
    mkLambdaFVars #[n] (← mkAppM ``HAdd.hAdd #[n, mkNatLit 1])
  logInfo m!"{f} : {← inferType f}"

end DefEqTable
