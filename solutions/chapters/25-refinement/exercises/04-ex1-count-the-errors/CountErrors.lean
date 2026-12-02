-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CountErrors
Warm-up for lesson 25-04. A request log keeps the HTTP status code of every response. The spec
counts the server errors (codes 500 and above) one entry at a time; a loop counts them with a
running total. Prove what the loop computes, then prove the `@[csimp]` theorem that lets compiled
code run the loop.
-/
namespace CountErrors

/-- The spec: how many codes in the log are server errors (500 or above), one entry at a time. -/
def countErrors : List Nat → Nat
  | [] => 0
  | c :: cs => (if 500 ≤ c then 1 else 0) + countErrors cs

/-- The loop: carry the count so far in `acc`. -/
def countErrorsAcc : List Nat → Nat → Nat
  | [], acc => acc
  | c :: cs, acc => countErrorsAcc cs (if 500 ≤ c then acc + 1 else acc)

/-- The fast version: the loop, started at `0`. -/
def countErrorsTR (codes : List Nat) : Nat := countErrorsAcc codes 0

/-- What the loop computes from any count so far. -/
theorem countErrorsAcc_eq (codes : List Nat) (acc : Nat) :
    countErrorsAcc codes acc = acc + countErrors codes := by
  -- >>> GAP g1 (warm-up): induction on the log, with the count so far left free.
  induction codes generalizing acc with
  | nil =>
    simp only [countErrorsAcc, countErrors]
    omega
  | cons c cs ih =>
    simp only [countErrorsAcc, countErrors]
    rw [ih]
    split <;> omega
  -- <<< GAP g1

/-- The two functions are equal, so compiled code may run `countErrorsTR` wherever
`countErrors` appears. -/
@[csimp] theorem countErrors_eq_countErrorsTR : @countErrors = @countErrorsTR := by
  -- >>> GAP g2 (warm-up): one log at a time, then the loop's lemma at count 0.
  funext codes
  rw [countErrorsTR, countErrorsAcc_eq]
  omega
  -- <<< GAP g2

end CountErrors
