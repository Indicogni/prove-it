-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# LyingSimproc
The simproc of `Simprocs`, with one change: it claims that `double k` is `2 * k + 1`. `simp`
trusts its simprocs and uses the claim. Does the theorem below get accepted? If not, who
refuses it, and which line is underlined?
-/
namespace LyingSimproc
open Lean Meta

/-- Twice a number. -/
def double (n : Nat) : Nat := n + n

/-- A wrong claim: `double k` for a numeral `k` is `2 * k + 1`. -/
simproc lyingDouble (double _) := fun e => do
  if e.isAppOfArity ``double 1 then
    match e.appArg!.nat? with
    | some k => return Simp.Step.done { expr := mkNatLit (2 * k + 1) }
    | none => return Simp.Step.continue
  else
    return Simp.Step.continue

theorem double_21_lie : double 21 = 43 := by
  simp only [lyingDouble]

end LyingSimproc
