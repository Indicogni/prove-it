-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FirstFailure
A second polynomial that starts with a run of primes, like Euler's n² + n + 41. You write one
number: the first input where its value is not prime. You write no proof.
-/
namespace FirstFailure

/-- `isPrime n` is `true` when `n` is at least 2 and no number from 2 to `n - 1` divides it.
It tries every candidate, so it is slow for large `n` and fine for the numbers in this file. -/
def isPrime (n : Nat) : Bool :=
  2 ≤ n && ((List.range n).drop 2).all (fun d => n % d != 0)

/-- 2n² + 29: another polynomial that starts with a run of primes. -/
def secondPoly (n : Nat) : Nat := 2 * n * n + 29

-- To try an input in the browser version, add a line like  #eval isPrime (secondPoly 5)
-- below this comment, and read Lean's answer beside it.
-- To try every input below a bound at once, use the line from the chapter's hook, with your
-- own bound in place of n:  #eval (List.range n).all (fun k => isPrime (secondPoly k))
-- It answers true when the value is prime for every input from 0 up to n - 1.

/-- The first input where the value of `secondPoly` is not prime. -/
def firstFailure : Nat :=
  -- >>> GAP g1 (warm-up): the first n, a natural number (0, 1, 2, …), where isPrime (secondPoly n) is false
  sorry -- GAP
  -- <<< GAP g1

end FirstFailure
