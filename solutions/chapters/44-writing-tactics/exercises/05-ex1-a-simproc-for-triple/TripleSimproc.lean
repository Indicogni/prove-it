-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# TripleSimproc
Warm-up for lesson 44-05: a simproc that turns `triple k`, for a numeral `k`, into the numeral
three times `k`, with no proof attached, and two theorems that use it. The course's hidden checks
use your simproc on goals this file does not state. Who checks the numeral it returns?
-/
namespace TripleSimproc
open Lean Meta

/-- Three times a number. -/
def triple (n : Nat) : Nat := n + n + n

/-- `triple k` for a numeral `k` becomes the numeral `3 * k`; anything else is left alone. -/
simproc reduceTriple (triple _) := fun e => do
  -- >>> GAP g1 (warm-up): the body of `reduceTriple`.
  if e.isAppOfArity ``triple 1 then
    match e.appArg!.nat? with
    | some k => return Simp.Step.done { expr := mkNatLit (3 * k) }
    | none => return Simp.Step.continue
  else
    return Simp.Step.continue
  -- <<< GAP g1

/-- Three sevens. -/
theorem triple_7 : triple 7 = 21 := by
  -- >>> GAP g2 (warm-up): one step: `simp only` with your simproc.
  simp only [reduceTriple]
  -- <<< GAP g2

/-- Two triples in one goal. -/
theorem triple_sum : triple 2 + triple 3 = 15 := by
  -- >>> GAP g3 (warm-up): a proof that uses your simproc.
  simp only [reduceTriple]
  -- <<< GAP g3

end TripleSimproc
