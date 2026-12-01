-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PaperEvidence
Maintainer evidence for the checkpoint 1 paper item (not a learner file): the claim of part 1
holds with the witness the rubric names, the hypothesis it needs cannot be dropped, and the Lean
proof part 2 shows builds.
-/
namespace PaperEvidence

/-- Part 1: every positive number has a strictly larger multiple; the witness is `2 * n`. -/
theorem larger_multiple (n : Nat) (hn : 0 < n) : ∃ m : Nat, n ∣ m ∧ n < m :=
  ⟨2 * n, ⟨2, Nat.mul_comm 2 n⟩, by omega⟩

/-- Without `0 < n` the claim fails at `n = 0`: the only multiple of 0 is 0. -/
theorem zero_has_none : ¬ ∃ m : Nat, 0 ∣ m ∧ 0 < m := by
  rintro ⟨m, ⟨c, hc⟩, hm⟩
  rw [Nat.zero_mul] at hc
  omega

/-- Part 2, as shown to the learner. -/
theorem repeats_every_six (s : Nat → Nat) (h : ∀ n : Nat, s (n + 3) = s n) (a : Nat) :
    s (a + 6) = s a :=
  calc s (a + 6) = s (a + 3 + 3) := by rfl
    _ = s (a + 3) := h (a + 3)
    _ = s a := h a

end PaperEvidence
