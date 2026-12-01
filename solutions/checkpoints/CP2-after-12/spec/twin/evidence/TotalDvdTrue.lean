-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TotalDvdTrue
Maintainer evidence for `VERDICTS.toml` (not a learner file, not a fixture): pull request 1's
lemma with `Nat.dvd_add` in place of the declared axiom.
If every number in a list is a multiple of 3, then so is their total. `total` adds the numbers of
a list from the left end.
-/
namespace TotalDvdTrue

/-- The sum of the numbers of a list; 0 for the empty list. -/
def total (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | x :: rest => x + total rest


/-- If every number in `xs` is a multiple of 3, so is `total xs`. -/
theorem three_dvd_total (xs : List Nat) (h : ∀ x ∈ xs, 3 ∣ x) : 3 ∣ total xs := by
  induction xs with
  | nil =>
    exact Nat.dvd_zero 3
  | cons y ys ih =>
    unfold total
    have hy : 3 ∣ y := h y (by simp)
    have hys : ∀ x ∈ ys, 3 ∣ x := by
      intro x hx
      exact h x (by simp [hx])
    exact Nat.dvd_add hy (ih hys)

end TotalDvdTrue
