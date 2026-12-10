-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# CheckedNames
A program that looks up a declaration needs its name as a value of type `Name`. Lean has two ways
to write one: with one backtick and with two. Here both are written with the same typo, `dvd_tran`
for `dvd_trans`, inside programs that nothing runs until an `#eval` asks. Which typo does Lean
catch while it reads the file, and which one only when the program runs?
-/
namespace CheckedNames
open Lean Meta Elab Tactic

-- One backtick: a name, any name. Lean accepts this definition.
/-- The type of the declaration called `Nat.dvd_tran`, looked up when the program runs. -/
def lookUp : MetaM Expr := do
  return (← getConstInfo `Nat.dvd_tran).type

-- Running it.
/-- error: Unknown constant `Nat.dvd_tran` -/
#guard_msgs in
#eval show MetaM Unit from do
  logInfo m!"{← lookUp}"

-- Two backticks: the same typo, in a program that nothing runs.
/-- error: Unknown constant `Nat.dvd_tran` -/
#guard_msgs in
example : MetaM Expr := do
  return (← getConstInfo ``Nat.dvd_tran).type

end CheckedNames
