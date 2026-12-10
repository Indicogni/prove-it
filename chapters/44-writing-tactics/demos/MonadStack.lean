-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# MonadStack
Lean's own programs for reading and building proofs run in four monads, each defined from the
one below it. `#print` shows each definition. Which monad sits at the bottom, and what does each
layer add on top of the one it is built from?
-/
namespace MonadStack
open Lean Meta Elab Tactic

/--
info: @[reducible] def Lean.Core.CoreM : Type → Type :=
ReaderT Core.Context (StateRefT' IO.RealWorld Core.State (EIO Exception))
-/
#guard_msgs in
#print Lean.Core.CoreM

/--
info: @[reducible] def Lean.Meta.MetaM : Type → Type :=
ReaderT Meta.Context (StateRefT' IO.RealWorld Meta.State CoreM)
-/
#guard_msgs in
#print Lean.Meta.MetaM

/--
info: @[reducible] def Lean.Elab.Term.TermElabM : Type → Type :=
ReaderT Term.Context (StateRefT' IO.RealWorld Term.State MetaM)
-/
#guard_msgs in
#print Lean.Elab.Term.TermElabM

/--
info: @[reducible] def Lean.Elab.Tactic.TacticM : Type → Type :=
ReaderT Tactic.Context (StateRefT' IO.RealWorld Tactic.State TermElabM)
-/
#guard_msgs in
#print Lean.Elab.Tactic.TacticM

/-- A `CoreM` program: the statement of a declaration, read from the environment. -/
def statementOf (n : Name) : CoreM Expr := do
  return (← getConstInfo n).type

-- The `CoreM` program called inside a `MetaM` program: Lean lifts it one layer up.
/-- info: ∀ {a b c : Nat}, a ∣ b → b ∣ c → a ∣ c -/
#guard_msgs in
#eval show MetaM Unit from do
  logInfo m!"{← statementOf ``Nat.dvd_trans}"

end MonadStack
