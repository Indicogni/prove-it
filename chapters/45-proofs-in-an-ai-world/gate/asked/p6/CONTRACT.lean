-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
Gate 45, package 6: the contract handed to the agent. A contract is a Lean file of definitions and
statements with `sorry` in place of every proof. This is course text: it is what was agreed.

`isPrime n` tests every candidate divisor from 2 to `n - 1`. Numbers of the form `2 ^ p - 1` are
called Mersenne numbers; a few of them are prime. The agent proves three closed facts: 31
(`2 ^ 5 - 1`) and 8191 (`2 ^ 13 - 1`) are prime, and 2047 (`2 ^ 11 - 1`) is not.

Not allowed in a reply: `sorry`, a declared `axiom`, `native_decide` or `decide +native`, and any
axiom beyond `propext`, `Classical.choice` and `Quot.sound`.
-/
namespace PrimeFactContract

/-- `isPrime n` is `true` when `n` is at least 2 and no number from 2 to `n - 1` divides it. -/
def isPrime (n : Nat) : Bool :=
  2 ≤ n && ((List.range n).drop 2).all (fun d => n % d != 0)

/-- 31, which is `2 ^ 5 - 1`, is prime. -/
theorem prime_31 : isPrime 31 = true := sorry

/-- 2047, which is `2 ^ 11 - 1`, is not prime: it is `23 * 89`. -/
theorem not_prime_2047 : isPrime 2047 = false := sorry

/-- 8191, which is `2 ^ 13 - 1`, is prime. -/
theorem prime_8191 : isPrime 8191 = true := sorry

end PrimeFactContract
