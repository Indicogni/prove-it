-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# SimprocEverywhere
The same `simp` call on `double 21 = 42`, before and after a `simproc` line that names no simp
set. Which calls use the simproc: only those that name it, or every `simp` after it?
-/
namespace SimprocEverywhere
open Lean Meta

/-- Twice a number. -/
def double (n : Nat) : Nat := n + n

-- Before the simproc exists.
/-- error: `simp` made no progress -/
#guard_msgs in
example : double 21 = 42 := by
  simp

/-- `double k` for a numeral `k` becomes the numeral `2 * k`; anything else is left alone. -/
simproc reduceDouble (double _) := fun e => do
  if e.isAppOfArity ``double 1 then
    match e.appArg!.nat? with
    | some k => return Simp.Step.done { expr := mkNatLit (2 * k) }
    | none => return Simp.Step.continue
  else
    return Simp.Step.continue

-- After it: a plain `simp`, which names no simproc.
theorem by_plain_simp : double 21 = 42 := by
  simp

-- After it: `simp only` with an empty list.
/-- error: `simp` made no progress -/
#guard_msgs in
example : double 21 = 42 := by
  simp only []

end SimprocEverywhere
