-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CircularProof
Two proofs written as recursive functions. `double_eq` calls itself on `k`, one less than its
input `k + 1`. `double_eq_again` calls itself on its own input `n`: it assumes what it wants to
prove. Which one does Lean accept?
-/
namespace CircularProof

/-- Twice `n`, by adding 2 once per step down to 0. -/
def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2

theorem double_eq : (n : Nat) → double n = 2 * n
  | 0 => rfl
  | k + 1 => by
    rw [double, double_eq k]
    omega

theorem double_eq_again : (n : Nat) → double n = 2 * n
  | n => double_eq_again n

end CircularProof
