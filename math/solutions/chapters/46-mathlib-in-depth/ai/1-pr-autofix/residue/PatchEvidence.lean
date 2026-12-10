-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.Linter.Lint
/-!
# PatchEvidence
Protected evidence for AI item 46-ai1: the assistant's patched file on its own elaborates with no
warning and passes `#lint`, as its message says; a downstream use of the draft's name then fails
with an unknown identifier. Each pinned with `#guard_msgs`. Not a learner file. Check it with
`./prove check math/solutions/chapters/46-mathlib-in-depth/ai/1-pr-autofix/residue/PatchEvidence.lean`.
-/
namespace CoordSum

/-- The sum of the coordinates of a vector in `ℚ³`, a linear map to `ℚ`. -/
def coordSum : (Fin 3 → ℚ) →ₗ[ℚ] ℚ where
  toFun v := v 0 + v 1 + v 2
  map_add' v w := by
    simp only [Pi.add_apply]
    ring
  map_smul' c v := by
    simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]
    ring

/-- `coordSum` at a vector: the sum of its three coordinates. -/
theorem coordSum_apply (v : Fin 3 → ℚ) : coordSum v = v 0 + v 1 + v 2 := rfl

/--
info: -- Found 0 errors in 2 declarations (plus 3 automatically generated ones) in the current file with 15 linters


-- All linting checks passed!
-/
#guard_msgs (whitespace := lax) in
#lint

/-- error: Unknown identifier `coordSum__apply` -/
#guard_msgs (whitespace := lax) in
example (v : Fin 3 → ℚ) : coordSum v = v 0 + v 1 + v 2 := coordSum__apply v

end CoordSum
