-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaTerritory
Lesson 10-02. What `omega` usually proves: statements about `Nat` and `Int` built from
variables, numerals, `+`, `-` (truncated on `Nat`), multiplication by a numeral, `/` and `%` by
a numeral, divisibility by a numeral, comparisons, and `∧`, `∨`, `¬`, `→`, with hypotheses of
the same kind. Not always: chapter 11's `demos/RemainderSplit.lean` pins a true claim of this
kind that it does not prove in one step. Anything else (a product of two variables, `f x`,
`xs.length`) it treats as an unknown number, an *atom*. Every theorem below passes; one pinned
refusal shows `decide` on the same kind of claim.
-/
namespace OmegaTerritory

/-- The worked case of lesson 10-02: from `x ≤ y`, conclude `x ≤ y + 1`. -/
theorem le_add_one_of_le (x y : Nat) (h : x ≤ y) : x ≤ y + 1 := by
  omega

/-- The hook's claim, with the hypothesis that rules out 0. -/
theorem sub_add_one_of_pos (x : Nat) (h : 0 < x) : x - 1 + 1 = x := by
  omega

/-- The claim `decide` refused in `DecideFreeVars.lean`. -/
theorem mod_two_cases (n : Nat) : n % 2 = 0 ∨ n % 2 = 1 := by
  omega

theorem div_two_mul_le (n : Nat) : n / 2 * 2 ≤ n := by
  omega

theorem dvd_add_six (n : Nat) (h : 3 ∣ n) : 3 ∣ n + 6 := by
  omega

theorem dvd_of_six_dvd (n : Nat) (h : 6 ∣ n) : 3 ∣ n := by
  omega

theorem odd_ne_even (a b : Int) (h : 2 * a + 1 = 2 * b) : False := by
  omega

/-- `f x` is an atom: `omega` knows nothing about `f`, and needs nothing. -/
theorem atom_lt_succ (f : Nat → Nat) (x : Nat) : f x < f x + 1 := by
  omega

/-- A number whose last digit is 3 is odd: remainders by fixed numbers, and a variable. -/
theorem odd_of_last_digit_three (n : Nat) (h : n % 10 = 3) : n % 2 = 1 := by
  omega

-- The same claim, asked of `decide`.
/--
error: Expected type must not contain free variables
  n % 2 = 1

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
example (n : Nat) (h : n % 10 = 3) : n % 2 = 1 := by
  decide

/-- `xs.length` is an atom too. -/
theorem length_sub_add (xs : List Nat) (h : 3 < xs.length) : xs.length - 1 + 1 = xs.length := by
  omega

end OmegaTerritory
