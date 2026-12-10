-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TriKit (version 1)
Triangular numbers as an ordinary Lean file: `tri n = 0 + 1 + ⋯ + n`, defined by recursion, with
the two equations a client needs. Every declaration is visible to clients.
-/
namespace TriKit

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`, one term per step. -/
def tri : Nat → Nat
  | 0 => 0
  | n + 1 => tri n + (n + 1)

@[simp] theorem tri_zero : tri 0 = 0 := rfl

@[simp] theorem tri_succ (n : Nat) : tri (n + 1) = tri n + (n + 1) := rfl

end TriKit
