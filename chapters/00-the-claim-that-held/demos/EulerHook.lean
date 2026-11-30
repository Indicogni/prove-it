-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# EulerHook
The chapter 00 hook, math half: n² + n + 41 gives a prime for each of the first forty inputs,
and not for the forty-first. `isPrime` tries every candidate divisor, so it is a test you can
run, not a proof. Read-only, because `#eval` and everything in this file are taught from
chapter 01 on; lessons show it in the README hook and in `:::preview` folds only.
-/
namespace EulerHook

/-- `isPrime n` is `true` when `n` is at least 2 and no number from 2 to `n - 1` divides it.
It tries every candidate, so it is slow for large `n` and fine for the numbers in this file. -/
def isPrime (n : Nat) : Bool :=
  2 ≤ n && ((List.range n).drop 2).all (fun d => n % d != 0)

/-- info: true -/
#guard_msgs in
#eval (List.range 40).all (fun n => isPrime (n * n + n + 41))

/-- info: false -/
#guard_msgs in
#eval isPrime (40 * 40 + 40 + 41)

/-- info: 1681 -/
#guard_msgs in
#eval 40 * 40 + 40 + 41

/-- info: 1681 -/
#guard_msgs in
#eval 41 * 41

end EulerHook
