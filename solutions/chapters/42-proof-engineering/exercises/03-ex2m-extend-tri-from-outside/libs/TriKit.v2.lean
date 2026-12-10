-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
module
/-!
# TriKit (version 2)
Triangular numbers as a module. The API is version 1's: `tri`, `tri_zero`, `tri_succ`. Behind it,
`tri` now uses Gauss's closed form `n * (n + 1) / 2`, through a helper private to this module.
-/
namespace TriKit

/-- Private to this module: Gauss's closed form. -/
def gauss (n : Nat) : Nat := n * (n + 1) / 2

public section

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`, by Gauss's closed form. -/
def tri (n : Nat) : Nat := gauss n

@[simp] theorem tri_zero : tri 0 = 0 := by
  unfold tri gauss
  rfl

@[simp] theorem tri_succ (n : Nat) : tri (n + 1) = tri n + (n + 1) := by
  unfold tri gauss
  have h : (n + 1) * (n + 1 + 1) = n * (n + 1) + (n + 1) * 2 := by
    simp only [Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul]
    omega
  rw [h, Nat.add_mul_div_right _ _ (by decide)]

end

end TriKit
