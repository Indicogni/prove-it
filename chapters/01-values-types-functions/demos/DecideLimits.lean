-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# DecideLimits
Lessons 01-05 and 01-00: `decide` computes, so how far does it go? A sum of a thousand terms,
and a greatest common divisor computed by repeated subtraction, each checked once with `decide`
and once with `#guard`. Read-only: `termination_by`, `decreasing_by` and `omega` are taught in
chapters 09 and 07.
-/
namespace DecideLimits

/-- `sumTo n` is 0 + 1 + … + n. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

#guard sumTo 1000 == 500500

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : sumTo 1000 = 500500 := by decide

/-- The greatest common divisor by repeated subtraction (Euclid's original method): subtract the
smaller number from the larger until one of them is 0. -/
def gcdSub (a b : Nat) : Nat :=
  if a = 0 then b
  else if b = 0 then a
  else if a < b then gcdSub a (b - a)
  else gcdSub (a - b) b
termination_by a + b
decreasing_by all_goals omega

#guard gcdSub 12 18 == 6

/--
error: Tactic `decide` failed to reduce
  @decide (gcdSub 12 18 = 6) (instDecidableEqNat (gcdSub 12 18) 6)
to `true` or `false`.

After unfolding the instances `instDecidableEqNat` and `Nat.decEq`, reduction got stuck at
  (gcdSub 12 18).beq 6
-/
#guard_msgs in
example : gcdSub 12 18 = 6 := by decide

-- The kernel itself can unfold `gcdSub`: with `+kernel`, `decide` skips its own evaluation and
-- hands the computation to the kernel, which succeeds.
example : gcdSub 12 18 = 6 := by decide +kernel

-- A variable is fine when it is bounded: `decide` checks each `n` below 5 in turn.
example : ∀ n, n < 5 → n * n < 25 := by decide

end DecideLimits
