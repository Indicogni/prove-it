-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# Euler
Euler's polynomial n² + n + 41, ready to run: change an input on any `#eval` line and Lean
prints the new answer beside it. Each `#eval` evaluates one input, or one list of inputs.
Read-only course material: `#eval` is taught in chapter 01, and chapter 00 asks you to run it,
not to write it.
-/
namespace Euler

/-- `isPrime n` is `true` when `n` is at least 2 and no number from 2 to `n - 1` divides it.
It tries every candidate, so it is slow for large `n` and fine for the numbers in this file. -/
def isPrime (n : Nat) : Bool :=
  2 ≤ n && ((List.range n).drop 2).all (fun d => n % d != 0)

/-- Euler's polynomial. -/
def euler (n : Nat) : Nat := n * n + n + 41

-- The first forty values, for inputs 0 to 39.
#eval (List.range 40).map euler -- @at values

-- Is each of them prime?
#eval (List.range 40).all (fun n => isPrime (euler n)) -- @at first40

-- The last of the forty inputs.
#eval euler 39 -- @at at39
#eval isPrime (euler 39) -- @at prime39

-- The forty-first input.
#eval euler 40 -- @at at40
#eval isPrime (euler 40) -- @at prime40
#eval 41 * 41 -- @at square41

-- The input after that.
#eval euler 41 -- @at at41
#eval isPrime (euler 41) -- @at prime41
#eval 41 * 43 -- @at product4143

-- Every input below 100 where the value is not prime.
#eval (List.range 100).filter (fun n => !isPrime (euler n)) -- @at fails100
#eval ((List.range 100).filter (fun n => !isPrime (euler n))).length -- @at count100

-- Two more inputs where 41 divides n or n + 1, and the product each value equals.
#eval euler 81 -- @at at81
#eval 41 * 163 -- @at product41163
#eval euler 82 -- @at at82
#eval 41 * 167 -- @at product41167

-- An input that fails with other factors.
#eval euler 44 -- @at at44
#eval 43 * 47 -- @at product4347

end Euler
