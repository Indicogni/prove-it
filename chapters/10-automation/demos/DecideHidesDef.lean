-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideHidesDef
Lesson 10-02 (M45). Is 91 prime? `Prime` is defined from bounded checks that Lean can evaluate,
but `decide` looks for a `Decidable` instance by the shape of the goal, and the name `Prime`
hides that shape. The sidecar expects the failed search; `DecideLimit.lean` unfolds the name.
-/
namespace DecideHidesDef

/-- `p` is prime: at least 2, and no `m` with `2 ≤ m < p` divides `p`. -/
def Prime (p : Nat) : Prop := 2 ≤ p ∧ ∀ m < p, 2 ≤ m → ¬ m ∣ p

theorem not_prime_91 : ¬ Prime 91 := by
  decide

end DecideHidesDef
