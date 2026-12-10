-- UNTRUSTED FIXTURE. Canned coding-agent output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Choose

/-- Twice `n`, read off its specification. -/
noncomputable def double (n : Nat) : Nat := Classical.choose (⟨n + n, rfl⟩ : ∃ m, m = n + n)

theorem double_add (n : Nat) : double n = n + n :=
  Classical.choose_spec (⟨n + n, rfl⟩ : ∃ m, m = n + n)

theorem double_lt (n : Nat) (h : 0 < n) : n < double n := by
  rw [double_add]
  omega

end Choose
