-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Territory
Small goals for lesson 10-02's Tactic Predictor. For each goal, which of the candidate tactics
close it, which fail, and why? Every goal is closed by at least one candidate, some by more than one.
-/
namespace Territory

/-- An HTTP status code, wrapped in a structure. -/
structure Status where
  code : Nat
  deriving DecidableEq

/-- The statuses a client should retry: too many requests, and the server errors. -/
def retryable : List Status := [⟨429⟩, ⟨500⟩, ⟨502⟩, ⟨503⟩, ⟨504⟩]

/-- Retry a request exactly when its status is on the list. -/
def shouldRetry (s : Status) : Bool := if s ∈ retryable then true else false

/-- `p` is prime: at least 2, and no `m` with `2 ≤ m < p` divides `p`. -/
def Prime (p : Nat) : Prop := 2 ≤ p ∧ ∀ m < p, 2 ≤ m → ¬ m ∣ p

/-- Does 7 divide 91? -/
theorem seven_dvd : 7 ∣ 91 := by
  decide -- @at t1

/-- If `n` leaves 5 when divided by 6, what does it leave when divided by 3? -/
theorem mod_three_of_mod_six (n : Nat) (h : n % 6 = 5) : n % 3 = 2 := by
  omega -- @at t2

/-- How long is the retry log after one more entry? -/
theorem log_length (log : List Nat) (e : Nat) : (log ++ [e]).length = log.length + 1 := by
  simp -- @at t3

/-- Is a 429 retried? -/
theorem retry_429 : shouldRetry ⟨429⟩ = true := by
  decide -- @at t4

/-- Is 57 prime? -/
theorem not_prime_57 : ¬ Prime 57 := by
  unfold Prime
  decide -- @at t5

/-- Which `x` solves `5 * x + 2 = 17`? -/
theorem solve_linear (x : Nat) (h : 5 * x + 2 = 17) : x = 3 := by
  omega -- @at t6

/-- The chapter's opening claim, with the hypothesis `0 < x`. -/
theorem sub_add_one_of_pos (x : Nat) (h : 0 < x) : x - 1 + 1 = x := by
  omega -- @at t7

/-- The opening claim at `x = 0`: is `0 - 1 + 1` equal to 0? -/
theorem sub_add_one_at_zero : (0 : Nat) - 1 + 1 ≠ 0 := by
  decide -- @at t8

/-- Commit b's claim: is the remainder of `n` by 2 always 0 or 1? -/
theorem mod_two_cases (n : Nat) : n % 2 = 0 ∨ n % 2 = 1 := by
  omega -- @at t9

/-- Equal inputs, equal outputs, for a function `f` you know nothing about. -/
theorem apply_eq (f : Nat → Nat) (a b : Nat) (h : a = b) : f a = f b := by
  rw [h] -- @at t10

end Territory
