-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ReviewDecidePrime
The toy key rests on three facts: 59 is prime, 509 is prime, and 5 shares no factor with
`29464 = 58 * 508`. `decide` tries each one, and `norm_num` tries the one `decide` cannot do.
Which of the three goes past `decide`'s limit, and what does the message say?
-/
namespace ReviewDecidePrime

theorem prime_59_by_decide : Nat.Prime 59 := by
  decide

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
theorem prime_509_by_decide : Nat.Prime 509 := by
  decide

theorem prime_509_by_norm_num : Nat.Prime 509 := by
  norm_num

theorem coprime_by_decide : Nat.Coprime 5 29464 := by
  decide

theorem phi_toy : 58 * 508 = 29464 := by
  norm_num

end ReviewDecidePrime
