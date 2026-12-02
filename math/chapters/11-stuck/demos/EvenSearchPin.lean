-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib

/-!
# EvenSearchPin
Evidence for `../live/EvenSearch.lean` and the 11-03 `:::from-math` fold: on the course's Mathlib
pin, `exact?` closes the even product in one step, in both forms. Not linked from any page.
-/
namespace EvenSearchPin

/--
info: Try this:
  [apply] exact Nat.even_mul_succ_self n
-/
#guard_msgs in
example (n : ℕ) : Even (n * (n + 1)) := by
  exact?

/--
info: Try this:
  [apply] exact Nat.two_dvd_mul_add_one n
-/
#guard_msgs in
example (n : ℕ) : 2 ∣ n * (n + 1) := by
  exact?

end EvenSearchPin
