-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideOrOmega
Warm-up for lesson 10-02: four goals, one tactic each. Two are closed questions and two are
arithmetic with variables. The grader accepts exactly one tactic per proof. It leaves out goals
that need more than one step.
-/
namespace DecideOrOmega

/-- An HTTP status code, wrapped in a structure. -/
structure Status where
  code : Nat
  deriving DecidableEq

/-- The statuses a client should retry: too many requests, and the server errors. -/
def retryable : List Status := [⟨429⟩, ⟨500⟩, ⟨502⟩, ⟨503⟩, ⟨504⟩]

/-- Retry a request exactly when its status is on the list. -/
def shouldRetry (s : Status) : Bool := if s ∈ retryable then true else false

/-- 9 divides 117. -/
theorem nine_dvd : 9 ∣ 117 := by
  -- >>> GAP g1 (warm-up): one tactic proves that 9 divides 117.
  sorry -- GAP
  -- <<< GAP g1

/-- A number that ends in the digit 7 leaves remainder 2 when divided by 5. -/
theorem mod_five_of_mod_ten (n : Nat) (h : n % 10 = 7) : n % 5 = 2 := by
  -- >>> GAP g2 (warm-up): one tactic proves it for every n with h.
  sorry -- GAP
  -- <<< GAP g2

/-- A 404 (not found) is not retried. -/
theorem no_retry_404 : shouldRetry ⟨404⟩ = false := by
  -- >>> GAP g3 (warm-up): one tactic shows that 404 is not retried.
  sorry -- GAP
  -- <<< GAP g3

/-- If `x < y`, then `2 * x + 1 < 2 * y`. -/
theorem double_lt (x y : Nat) (h : x < y) : 2 * x + 1 < 2 * y := by
  -- >>> GAP g4 (warm-up): one tactic proves it for every x and y with h.
  sorry -- GAP
  -- <<< GAP g4

/-- Witness: `mod_five_of_mod_ten` at `n := 17`. -/
theorem mod_five_of_mod_ten_witness : 17 % 5 = 2 :=
  mod_five_of_mod_ten 17 (by decide)

/-- Witness: `double_lt` at `x := 1`, `y := 2`. -/
theorem double_lt_witness : 2 * 1 + 1 < 2 * 2 :=
  double_lt 1 2 (by decide)

end DecideOrOmega
