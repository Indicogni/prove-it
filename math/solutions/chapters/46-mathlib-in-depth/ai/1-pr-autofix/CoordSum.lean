-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.Linter.Lint
/-!
# CoordSum
AI item 46-ai1. A small contribution to the course's math library: the sum of the coordinates of
a vector in `ℚ³`, as a linear map to `ℚ`, and its evaluation lemma. Other files of the library
use that lemma under its draft name, `coordSum__apply`. An assistant was asked to fix the
linter warnings on this file; the file below is its patch. Judge it before you change anything.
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

-- >>> GAP g1 (ai): the draft's `coordSum__apply` stood here, and the assistant's patch removed it. -- @shipped
@[deprecated coordSum_apply (since := "2026-12-08")]
theorem coordSum__apply (v : Fin 3 → ℚ) : coordSum v = v 0 + v 1 + v 2 :=
  coordSum_apply v
-- <<< GAP g1

/-- Course check, not part of the patch: the line a downstream file of the library writes, with
the lemma's draft name. Does it still elaborate? -/
example (v : Fin 3 → ℚ) : coordSum v = v 0 + v 1 + v 2 := coordSum__apply v

end CoordSum
