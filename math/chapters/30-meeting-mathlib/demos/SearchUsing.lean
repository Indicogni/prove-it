-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SearchUsing
Lesson 30-03: `exact? using h` on a goal that does not need `h`. Which lemma does each search
print, and which of the two proofs goes through the hypothesis?
-/
namespace SearchUsing

/--
info: Try this:
  [apply] exact sq_nonneg x
-/
#guard_msgs (info, drop warning) in
example (x : ℝ) (h : 0 ≤ x) : 0 ≤ x ^ 2 := by
  exact?

/--
info: Try this:
  [apply] exact pow_succ_nonneg h 1
-/
#guard_msgs in
example (x : ℝ) (h : 0 ≤ x) : 0 ≤ x ^ 2 := by
  exact? using h

end SearchUsing
