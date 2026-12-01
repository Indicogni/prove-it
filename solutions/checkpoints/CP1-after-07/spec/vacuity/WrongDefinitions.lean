-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrongDefinitions
Maintainer evidence for checkpoint 1's Part B (not a learner file, not graded). Each plausible
wrong body of `Bounded` makes at least one locked theorem false; each `theorem` here proves that
negation on a copy of the supplied objects. `./prove dev vacuity` cannot run these variants yet
(DECISIONS/open-CP1-engine-requests.md §2), so this file records them, checked with
`lake env lean` on the pin.
-/
namespace WrongDefinitions
def backoff (k : Nat) : Nat := 3 * k + 2
def Covers (t w : Nat) : Prop := w ≤ t
def flat (_ : Nat) : Nat := 30
def cycle (k : Nat) : Nat := k % 4 + 1
def cappedAt (c _ : Nat) : Nat := c
def stepUp (k : Nat) : Nat := k + 1
def twice (k : Nat) : Nat := 2 * k + 1
def ramp (c k : Nat) : Nat := k + c + 1

-- swapped order: ∀ k, ∃ t: the kill on backoff is false for it
def B1 (s : Nat → Nat) : Prop := ∀ k : Nat, ∃ t : Nat, Covers t (s k)
theorem b1_kill_false : ¬ (¬ B1 backoff) := fun h => h (fun _ => ⟨backoff _, Nat.le_refl _⟩)
-- swapped arguments: ∃ t, ∀ k, Covers (s k) t: t = 0 works for every s
def B2 (s : Nat → Nat) : Prop := ∃ t : Nat, ∀ k : Nat, Covers (s k) t
theorem b2_kill_false : ¬ (¬ B2 backoff) := fun h => h ⟨0, fun _ => Nat.zero_le _⟩
-- lists the objects: the family theorem fails at c = 0
def B3 (s : Nat → Nat) : Prop := s = flat ∨ s = cycle
theorem b3_family_false : ¬ (∀ c : Nat, B3 (cappedAt c)) := by
  intro h
  rcases h 0 with h0 | h0
  · have := congrFun h0 0
    simp [cappedAt, flat] at this
  · have := congrFun h0 0
    simp [cappedAt, cycle] at this
-- pointwise order "∀ k, ∃ t" with strict cover, and ∃ k, ∀ t (nonsense): holds_ref false
def B4 (s : Nat → Nat) : Prop := ∃ k : Nat, ∀ t : Nat, Covers t (s k)
theorem b4_holds_false : ¬ B4 flat := by
  rintro ⟨k, hk⟩
  have := hk 0
  simp [Covers, flat] at this
-- True and False
theorem true_kill_false : ¬ (¬ (fun (_ : Nat → Nat) => True) backoff) := fun h => h trivial
theorem false_holds_false : ¬ (fun (_ : Nat → Nat) => False) flat := fun h => h
-- constant-only reading: ∃ t, ∀ k, s k = t: bounded_cycle is false for it
def B5 (s : Nat → Nat) : Prop := ∃ t : Nat, ∀ k : Nat, s k = t
theorem b5_cycle_false : ¬ B5 cycle := by
  rintro ⟨t, ht⟩
  have h0 := ht 0
  have h1 := ht 1
  simp [cycle] at h0 h1
  omega
-- reads finitely many fixed indices (found by an adversarial reader of the first build): it passes
-- every other locked theorem, and `not_bounded_of_outgrows` is false for it, at the schedule that
-- waits 0 seconds for retries 0 to 5 and then grows
def B6 (s : Nat → Nat) : Prop :=
  ∃ t : Nat, Covers t (s 0) ∧ Covers t (s 1) ∧ Covers t (s 2) ∧ Covers (s 3) (s 4)
theorem b6_outgrows_false :
    ¬ (∀ s : Nat → Nat, (∀ t : Nat, ∃ k : Nat, t < s k) → ¬ B6 s) := by
  intro h
  apply h (fun k => k - 5) (fun t => ⟨t + 6, by omega⟩)
  exact ⟨0, Nat.le_refl 0, Nat.le_refl 0, Nat.le_refl 0, Nat.le_refl 0⟩
end WrongDefinitions

/-! The twin's finite-prefix reading (term 5 at most term 4, and one bound for terms 0 to 2) fails
`not_bounded_of_exceeds` in the same way. -/
namespace WrongDefinitionsTwin
def Bounds (b x : Nat) : Prop := x ≤ b
def B6 (u : Nat → Nat) : Prop :=
  ∃ b : Nat, Bounds b (u 0) ∧ Bounds b (u 1) ∧ Bounds b (u 2) ∧ Bounds (u 4) (u 5)
theorem b6_exceeds_false :
    ¬ (∀ u : Nat → Nat, (∀ m : Nat, ∃ n : Nat, m < u n) → ¬ B6 u) := by
  intro h
  apply h (fun n => n - 6) (fun m => ⟨m + 7, by omega⟩)
  exact ⟨0, Nat.le_refl 0, Nat.le_refl 0, Nat.le_refl 0, Nat.le_refl 0⟩
end WrongDefinitionsTwin
