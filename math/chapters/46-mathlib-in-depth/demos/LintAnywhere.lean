-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# LintAnywhere
Lesson 46-02: this file imports one module of linear algebra and no linter module. Does `#lint`
run here, and which declaration linters does it use?
-/
namespace LintAnywhere

/-- The sum of the two entries of a vector in `ℚ²`. -/
def entrySum (v : Fin 2 → ℚ) : ℚ := v 0 + v 1

/--
info: -- Found 0 errors in 1 declarations (plus 1 automatically generated ones) in the current file with 15 linters

-- All linting checks passed!
-/
#guard_msgs (whitespace := lax) in
#lint

end LintAnywhere
