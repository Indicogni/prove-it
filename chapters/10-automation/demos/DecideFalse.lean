-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideFalse
Lesson 10-02. Asked to prove that 91 is prime, `decide` evaluates the claim, gets `false`, and
says so: a decider that answers "no" refutes the statement instead of failing to find a proof.
The sidecar expects that message.
-/
namespace DecideFalse

/-- `p` is prime: at least 2, and no `m` with `2 ≤ m < p` divides `p`. -/
def Prime (p : Nat) : Prop := 2 ≤ p ∧ ∀ m < p, 2 ≤ m → ¬ m ∣ p

theorem prime_91 : Prime 91 := by
  unfold Prime
  decide

end DecideFalse
