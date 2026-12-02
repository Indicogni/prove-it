-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# DecideLimits
Three claims about `30031` and one about every natural number. `decide` and `norm_num` each try.
Which tactic closes which goal, and what do the failures say?
-/
namespace DecideLimits

theorem dvd_by_decide : 59 ∣ 30031 := by
  decide

theorem dvd_by_norm_num : 59 ∣ 30031 := by
  norm_num

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
theorem not_prime_by_decide : ¬ Nat.Prime 30031 := by
  decide

theorem not_prime_by_norm_num : ¬ Nat.Prime 30031 := by
  norm_num

/--
error: failed to synthesize
  Decidable (∀ (n : ℕ), n ∣ n)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
theorem dvd_refl_by_decide : ∀ n : ℕ, n ∣ n := by
  decide

end DecideLimits
