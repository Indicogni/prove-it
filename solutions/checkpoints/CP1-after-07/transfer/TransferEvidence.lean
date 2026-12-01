-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TransferEvidence
Maintainer evidence for `ANSWERS.md` (not a learner file): each answer to the two transfer probes
is a theorem here. Checked by `./prove check` with `TransferEvidence.check.toml`.
-/
namespace TransferEvidence

/-! ## Probe 1: `∃ t : Nat, ∀ k : Nat, k % 4 < t` and its swap -/

/-- True, with `t = 4`: every remainder on division by 4 is below 4. -/
theorem four_beats_all : ∃ t : Nat, ∀ k : Nat, k % 4 < t :=
  ⟨4, fun k => Nat.mod_lt k (by decide)⟩

/-- The swapped version holds too; it is the weaker claim. -/
theorem swapped_holds : ∀ k : Nat, ∃ t : Nat, k % 4 < t :=
  fun k => ⟨4, Nat.mod_lt k (by decide)⟩

/-- For another body the two orders part ways: `∀ k, ∃ t, k < t` holds, `∃ t, ∀ k, k < t` fails. -/
theorem order_matters : (∀ k : Nat, ∃ t : Nat, k < t) ∧ ¬ ∃ t : Nat, ∀ k : Nat, k < t := by
  constructor
  · intro k
    exact ⟨k + 1, by omega⟩
  · rintro ⟨t, ht⟩
    have h := ht t
    omega

/-! ## Probe 2: which formula follows from the rule `p → q`? -/

def Covers (t w : Nat) : Prop := w ≤ t

/-- The contrapositive follows from the rule, for every `t` and `s`. -/
theorem contrapositive (t : Nat) (s : Nat → Nat) (rule : Covers t (s 1) → Covers t (s 0)) :
    ¬ Covers t (s 0) → ¬ Covers t (s 1) :=
  fun h0 h1 => h0 (rule h1)

/-- The inverse does not: at `t = 5` with waits 0 and 10, the rule holds, the timeout misses
retry 1, and it still covers retry 0. -/
theorem inverse_fails :
    ¬ ∀ (t : Nat) (s : Nat → Nat), (Covers t (s 1) → Covers t (s 0)) →
      (¬ Covers t (s 1) → ¬ Covers t (s 0)) := by
  intro h
  have hrule : Covers 5 ((fun k => 10 * k) 1) → Covers 5 ((fun k => 10 * k) 0) :=
    fun _ => Nat.zero_le 5
  have hmiss : ¬ Covers 5 ((fun k => 10 * k) 1) := by
    show ¬ 10 * 1 ≤ 5
    decide
  exact h 5 (fun k => 10 * k) hrule hmiss (Nat.zero_le 5)

end TransferEvidence
