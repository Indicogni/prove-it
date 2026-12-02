-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# DecideBounded
"The last digit of `n ^ 5` is the last digit of `n`." Three kinds of evidence for that claim: a
`#guard` over the first 1001 numbers, `decide` on every `n` below 100, and `decide` on every `n`
below 1000. Which of them go through, and what does each one cover?
-/
namespace DecideBounded

#guard (List.range 1001).all (fun n => n ^ 5 % 10 == n % 10)

theorem below_100 : ∀ n < 100, n ^ 5 % 10 = n % 10 := by
  decide

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
theorem below_1000 : ∀ n < 1000, n ^ 5 % 10 = n % 10 := by
  decide

end DecideBounded
