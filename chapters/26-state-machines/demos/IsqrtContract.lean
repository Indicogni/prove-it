-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IsqrtContract
A contract for a lemma. A supervisor fixes two statements about the integer square root, the
largest `r` with `r * r ≤ n`, and delegates the proofs. One reply writes `≤` where the second
statement has `<`. Does the weaker pair still pin down the square root?
-/
namespace IsqrtContract

/-- The integer square root, built one number at a time: from `isqrt n`, step up by one when the
next square still fits under `n + 1`. -/
def isqrt : Nat → Nat
  | 0 => 0
  | n + 1 => if (isqrt n + 1) * (isqrt n + 1) ≤ n + 1 then isqrt n + 1 else isqrt n

/-- Both statements of the contract at once, by induction on `n`. -/
theorem isqrt_spec (n : Nat) :
    isqrt n * isqrt n ≤ n ∧ n < (isqrt n + 1) * (isqrt n + 1) := by
  induction n with
  | zero => decide
  | succ n ih =>
    unfold isqrt
    split
    · simp only [Nat.add_mul, Nat.mul_add] at *
      omega
    · omega

/-- The contract, first statement: the square of the root fits under `n`. -/
theorem isqrt_le (n : Nat) : isqrt n * isqrt n ≤ n :=
  (isqrt_spec n).1

/-- The contract, second statement: the next square is above `n`. -/
theorem lt_succ_sq (n : Nat) : n < (isqrt n + 1) * (isqrt n + 1) :=
  (isqrt_spec n).2

/-- A wrong root: the root of `n - 1`. It is one too small exactly when `n` is a square. -/
def isqrtLow (n : Nat) : Nat := isqrt (n - 1)

/-- The wrong root meets the first statement for every `n`. -/
theorem low_le (n : Nat) : isqrtLow n * isqrtLow n ≤ n := by
  have h := isqrt_spec (n - 1)
  unfold isqrtLow
  omega

/-- The reply's second statement, with `≤` for `<`: the wrong root meets it for every `n`. -/
theorem low_le_succ_sq (n : Nat) : n ≤ (isqrtLow n + 1) * (isqrtLow n + 1) := by
  have h := isqrt_spec (n - 1)
  unfold isqrtLow
  omega

/-- The contract's second statement rejects the wrong root at `n = 4`. -/
theorem low_not_lt_succ_sq : ¬ (4 < (isqrtLow 4 + 1) * (isqrtLow 4 + 1)) := by
  decide

#eval isqrtLow 4 -- @at e1

#eval isqrt 4 -- @at e2

end IsqrtContract
