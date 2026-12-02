-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# ClassifyBvEvidence
Maintainer evidence for questions 2 and 7 of `ANSWERS.md` (not a learner file). A cap on a request
size: `bv_decide` without `unfold` reports a potentially spurious counterexample, with `capped x`
among the unknowns; with `unfold capped` it proves the claim, and the proof depends on one axiom
beyond the standard ones. Checked by `./prove check` with `ClassifyBvEvidence.check.toml`.
-/
namespace ClassifyBvEvidence

/-- A request size capped at 1000. -/
def capped (x : UInt64) : UInt64 := if x < 1000 then x else 1000

/--
error: The prover found a potentially spurious counterexample:
- It abstracted the following unsupported expressions as opaque variables:
  - capped x
Consider the following assignment:
capped x = 18446744073709551615
-/
#guard_msgs in
example (x : UInt64) : capped x ≤ 1000 := by
  bv_decide

theorem capped_le (x : UInt64) : capped x ≤ 1000 := by
  unfold capped
  bv_decide

end ClassifyBvEvidence
