-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Webhooks
Checkpoint CP4, spec item, software variant. A webhook receiver gets each event at least once and
sometimes more than once; `dedup` keeps one delivery of each event. Part A: you write `spec`, the
contract any such deduplicator must meet, and prove it for the supplied `dedup`. Part B, the audit
of three agents' packages, is in `VERDICTS.toml`. The task is in `README.md` next to this file.
-/
namespace Webhooks

/-- `remove x ids`: the list `ids` with every copy of `x` taken out, the rest in order. -/
def remove (x : Nat) : List Nat → List Nat
  | [] => []
  | y :: ys => if y = x then remove x ys else y :: remove x ys

/-- The deduplicator: the first delivery of each event is kept, later deliveries of the same event
are dropped. -/
def dedup : List Nat → List Nat
  | [] => []
  | x :: xs => x :: remove x (dedup xs)

/-- The team's lemma about `remove`: how often `y` occurs once every copy of `x` is taken out. -/
theorem count_remove (x y : Nat) (ys : List Nat) :
    (remove x ys).count y = if y = x then 0 else ys.count y := by
  induction ys with
  | nil => simp [remove]
  | cons z zs ih => by_cases h : z = x <;> by_cases h' : y = x <;> grind [remove]

/-- The team's lemma about `remove`: it invents no event. -/
theorem mem_of_mem_remove (x y : Nat) (ys : List Nat) (h : y ∈ remove x ys) : y ∈ ys := by
  induction ys with
  | nil => simp [remove] at h
  | cons z zs ih => grind [remove]

-- >>> GAP s1 (checkpoint): every event once and once only, and no event the log does not hold
def spec (f : List Nat → List Nat) : Prop :=
  ∀ xs : List Nat, (f xs).Pairwise (· ≠ ·) ∧ (∀ x ∈ xs, x ∈ f xs) ∧ (∀ x ∈ f xs, x ∈ xs)
-- <<< GAP s1

-- >>> GAP helpers (checkpoint): your own lemmas; you may leave this region empty
theorem full (xs : List Nat) : (∀ x ∈ xs, (dedup xs).count x = 1) ∧ (∀ x ∈ dedup xs, x ∈ xs) := by
  induction xs with
  | nil => simp [dedup]
  | cons x xs ih =>
    constructor
    · intro y hy
      simp only [dedup, List.count_cons, count_remove]
      grind
    · intro y hy
      simp only [dedup, List.mem_cons] at hy
      rcases hy with h | h
      · simp [h]
      · exact List.mem_cons_of_mem x (ih.2 y (mem_of_mem_remove x y _ h))
-- <<< GAP helpers

theorem spec_ref : spec dedup := by
  -- >>> GAP g1 (checkpoint): prove your contract for `dedup`
  intro xs
  refine ⟨?_, fun x hx => ?_, (full xs).2⟩
  · apply List.nodup_iff_count.2
    intro a
    by_cases ha : a ∈ xs
    · rw [(full xs).1 a ha]
      exact Nat.le_refl 1
    · have : a ∉ dedup xs := fun h => ha ((full xs).2 a h)
      rw [List.count_eq_zero_of_not_mem this]
      exact Nat.zero_le 1
  · exact List.count_pos_iff.1 (by rw [(full xs).1 x hx]; exact Nat.lt_add_one 0)
  -- <<< GAP g1

end Webhooks
