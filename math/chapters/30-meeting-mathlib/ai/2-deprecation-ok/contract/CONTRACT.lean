-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# CONTRACT
The statement handed to an assistant for AI item 30-ai2: a nonnegative real number is at least
its third. The assistant writes the proof. It may not change the statement.
-/
namespace ThirdLeContract

/-- A nonnegative real number is at least its third. -/
theorem third_le (x : ℝ) (hx : 0 ≤ x) : x / 3 ≤ x := sorry

end ThirdLeContract
