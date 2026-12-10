-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Mailing
Checkpoint CP4, spec item, software variant, twin. A newsletter goes to the subscribers of two
lists, and nobody may get it twice; `merge` builds the send list. Part A: you write `spec`, the
contract any such merge must meet, and prove it for the supplied `merge`. Part B, the audit of
three agents' packages, is in `VERDICTS.toml`. The task is in `README.md` next to this file.
-/
namespace Mailing

/-- `addNew sent xs`: the list `sent`, then each entry of `xs` that is not yet on the list being
built, in the order they come, so each subscriber is added the first time they come up. -/
def addNew (sent : List Nat) : List Nat → List Nat
  | [] => sent
  | x :: xs => if x ∈ sent then addNew sent xs else addNew (sent ++ [x]) xs

/-- The send list for the two subscriber lists `a` and `b`: one pass over both lists, starting
from an empty send list. -/
def merge (a b : List Nat) : List Nat := addNew [] (a ++ b)

-- >>> GAP s1 (checkpoint): every subscriber of either list once and once only, and nobody else
def spec (f : List Nat → List Nat → List Nat) : Prop :=
  ∀ q : List Nat × List Nat,
    (f q.1 q.2).Pairwise (· ≠ ·) ∧ (∀ x ∈ q.1, x ∈ f q.1 q.2) ∧ (∀ x ∈ q.2, x ∈ f q.1 q.2) ∧
      (∀ x ∈ f q.1 q.2, x ∈ q.1 ∨ x ∈ q.2)
-- <<< GAP s1

-- >>> GAP helpers (checkpoint): your own lemmas; you may leave this region empty
theorem addNew_full (xs : List Nat) : ∀ sent : List Nat, (∀ y ∈ sent, sent.count y = 1) →
    (∀ y, y ∈ sent ∨ y ∈ xs → (addNew sent xs).count y = 1) ∧
      (∀ y ∈ addNew sent xs, y ∈ sent ∨ y ∈ xs) := by
  induction xs with
  | nil =>
    intro sent h
    simp only [addNew, List.not_mem_nil, or_false]
    exact ⟨h, fun y hy => hy⟩
  | cons x xs ih =>
    intro sent h
    by_cases hx : x ∈ sent
    · simp only [addNew, hx, ↓reduceIte]
      obtain ⟨h1, h2⟩ := ih sent h
      constructor
      · intro y hy
        apply h1
        grind
      · intro y hy
        grind
    · have hs : ∀ y ∈ sent ++ [x], (sent ++ [x]).count y = 1 := by
        intro y hy
        rw [List.count_append]
        grind
      simp only [addNew, hx, ↓reduceIte]
      obtain ⟨h1, h2⟩ := ih (sent ++ [x]) hs
      constructor
      · intro y hy
        apply h1
        grind
      · intro y hy
        grind
-- <<< GAP helpers

theorem spec_ref : spec merge := by
  -- >>> GAP g1 (checkpoint): prove your contract for `merge`
  intro q
  have h := addNew_full (q.1 ++ q.2) [] (by simp)
  have mem : ∀ x ∈ q.1 ++ q.2, x ∈ merge q.1 q.2 := fun x hx =>
    List.count_pos_iff.1 (by rw [merge, h.1 x (Or.inr hx)]; exact Nat.lt_add_one 0)
  have back : ∀ x ∈ merge q.1 q.2, x ∈ q.1 ++ q.2 := fun x hx => by
    rcases h.2 x hx with h' | h'
    · simp at h'
    · exact h'
  refine ⟨?_, fun x hx => mem x (List.mem_append.2 (Or.inl hx)),
    fun x hx => mem x (List.mem_append.2 (Or.inr hx)), fun x hx => List.mem_append.1 (back x hx)⟩
  apply List.nodup_iff_count.2
  intro a
  by_cases ha : a ∈ q.1 ++ q.2
  · rw [merge, h.1 a (Or.inr ha)]
    exact Nat.le_refl 1
  · have : a ∉ merge q.1 q.2 := fun hm => ha (back a hm)
    rw [List.count_eq_zero_of_not_mem this]
    exact Nat.zero_le 1
  -- <<< GAP g1

end Mailing
