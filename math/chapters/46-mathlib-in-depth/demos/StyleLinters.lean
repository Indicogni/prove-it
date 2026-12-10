-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.FinCases

/-!
# StyleLinters
Lesson 46-02: Mathlib's style linters run while each command is elaborated, and a project that
depends on Mathlib switches them on with one option. A draft proof below works. What do the
linters say about how it is written?
-/
set_option linter.mathlibStandardSet true

namespace StyleLinters

/-- The pair sums of a vector in `ℚ³`: `(x, y, z) ↦ (x + y, y + z)`, a linear map to `ℚ²`. -/
def pairSums : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ) where
  toFun v := ![v 0 + v 1, v 1 + v 2]
  map_add' v w := by
    ext i
    fin_cases i <;> simp <;> ring
  map_smul' c v := by
    ext i
    fin_cases i <;> simp <;> ring

/--
warning: Unused tactic linter: there are no goals left for `done`.

Note: This linter can be disabled with `set_option linter.unusedTactic false`
-/
#guard_msgs (whitespace := lax) in
theorem pairSums_apply_zero (v : Fin 3 → ℚ) : pairSums v 0 = v 0 + v 1 := by
  simp [pairSums]
  done

/--
warning: `simp [pairSums] at h0` is a flexible tactic modifying `h0`. Try `simp?` and use the suggested `simp only [...]`. Alternatively, use `suffices` to explicitly state the simplified form.

Note: This linter can be disabled with `set_option linter.flexible false`
---
info: `exact h0`
uses `h0`, which was modified by the flexible tactic `simp` on line 47!
-/
#guard_msgs (whitespace := lax) in
theorem first_sum_zero (v : Fin 3 → ℚ) (h : pairSums v = 0) : v 0 + v 1 = 0 := by
  have h0 := congrFun h 0
  simp [pairSums] at h0
  exact h0

/--
warning: The `show` tactic should only be used to indicate intermediate goal states for readability.
However, this tactic invocation changed the goal. Please use `change` instead for these purposes.

Note: This linter can be disabled with `set_option linter.style.show false`
-/
#guard_msgs (whitespace := lax) in
theorem pairSums_apply_one' (v : Fin 3 → ℚ) : pairSums v 1 = v 1 + v 2 := by
  show v 1 + v 2 = v 1 + v 2
  rfl

/--
warning: This line exceeds the 100 character limit, please shorten it!

Note: This linter can be disabled with `set_option linter.style.longLine false`
-/
#guard_msgs (whitespace := lax) in
theorem pairSums_apply_one (v : Fin 3 → ℚ) : pairSums v 1 = v 1 + v 2 := by show (pairSums v) 1 = v 1 + v 2; simp [pairSums]

end StyleLinters
