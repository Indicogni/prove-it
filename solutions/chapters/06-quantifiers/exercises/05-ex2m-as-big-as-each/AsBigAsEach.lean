-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AsBigAsEach
Core exercise (math lens) for lesson 06-05. Two statements of the shape "for each …, there is …",
where the witness may depend on the names chosen before it: one about members of a list, one
about multiples. `a ∣ b` is read "a divides b" and typed `\mid`.
-/
namespace AsBigAsEach

/-- In every list of numbers, each member has a member at least as big as it. The lists are
arbitrary now, so `decide` cannot settle this. -/
theorem each_has_bigger_member : ∀ xs : List Nat, ∀ x ∈ xs, ∃ m ∈ xs, x ≤ m := by
  intro xs x hx
  -- >>> GAP g1 (core): give a member of xs, the proof that it is a member, and the inequality.
  exact ⟨x, hx, Nat.le_refl x⟩
  -- <<< GAP g1

/-- Every number has a multiple at least as large as itself. -/
theorem has_multiple_at_least : ∀ a : Nat, ∃ b : Nat, a ∣ b ∧ a ≤ b := by
  intro a
  -- >>> GAP g2 (core): give a multiple of a that depends on a, then the two proofs.
  exact ⟨a, Nat.dvd_refl a, Nat.le_refl a⟩
  -- <<< GAP g2

end AsBigAsEach
