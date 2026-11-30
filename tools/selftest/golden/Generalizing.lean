-- SPDX-License-Identifier: MIT
-- Golden case: `induction … generalizing`, so the hypothesis is quantified in each case.
def sumTo : Nat → Nat → Nat
  | 0, acc => acc
  | n + 1, acc => sumTo n (acc + n + 1)

theorem sumTo_acc (n acc : Nat) : sumTo n acc = sumTo n 0 + acc := by
  induction n generalizing acc with
  | zero => simp [sumTo]
  | succ k ih =>
    simp only [sumTo]
    rw [ih (acc + k + 1), ih (0 + k + 1)]
    omega
