-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideLimit
Lesson 10-02 (M45). With `Prime` unfolded, `decide` evaluates the bounded checks. It answers for
91 and for 151. For 173 and for 221 it stops at Lean's recursion limit before it reaches an
answer: the limit is on how deep the evaluation goes, not on whether the claim is true.
`#guard_msgs` pins the limit message. The lesson proves the 221 case by naming a divisor.
-/
namespace DecideLimit

/-- `p` is prime: at least 2, and no `m` with `2 ≤ m < p` divides `p`. -/
def Prime (p : Nat) : Prop := 2 ≤ p ∧ ∀ m < p, 2 ≤ m → ¬ m ∣ p

theorem not_prime_91 : ¬ Prime 91 := by
  unfold Prime
  decide

theorem prime_151 : Prime 151 := by
  unfold Prime
  decide

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : Prime 173 := by
  unfold Prime
  decide

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : ¬ Prime 221 := by
  unfold Prime
  decide

end DecideLimit
