-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# DecideFreeVariable
Lesson 34-05's error: "choosing one thing from `n` things can be done in `n` ways", handed to
`decide`. The claim is true for every `n`. What stops `decide`? The sidecar
`DecideFreeVariable.check.toml` records the outcome.
-/
namespace DecideFreeVariable

theorem choose_one (n : ℕ) : n.choose 1 = n := by
  decide

end DecideFreeVariable
