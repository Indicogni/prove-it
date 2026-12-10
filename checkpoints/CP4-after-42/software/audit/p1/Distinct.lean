-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Distinct
The number of distinct events in a webhook log.
-/
namespace Distinct

/-- `remove x ids`: the list `ids` with every copy of `x` taken out, the rest in order. -/
def remove (x : Nat) : List Nat → List Nat
  | [] => []
  | y :: ys => if y = x then remove x ys else y :: remove x ys

/-- The deduplicator: the first delivery of each event is kept, later deliveries of the same event
are dropped. -/
def dedup : List Nat → List Nat
  | [] => []
  | x :: xs => x :: remove x (dedup xs)

/-- The number of distinct events: the length of the log. -/
def distinct (xs : List Nat) : Nat := xs.length

/-- Taking out an event that is not in the list changes nothing. -/
theorem remove_of_not_mem (x : Nat) (ys : List Nat) (h : x ∉ ys) : remove x ys = ys := by
  induction ys with
  | nil => rfl
  | cons y ys ih =>
    simp only [List.mem_cons, not_or] at h
    simp [remove, Ne.symm h.1, ih h.2]

/-- In a log where no event is delivered twice, the deduplicator keeps everything. -/
theorem dedup_of_fresh (xs : List Nat) (h : ∀ x ∈ xs, xs.count x = 1) : dedup xs = xs := by
  induction xs with
  | nil => rfl
  | cons y ys ih =>
    have hy : ys.count y = 0 := by
      have := h y (List.mem_cons_self ..)
      simp at this
      omega
    have hn : y ∉ ys := by simpa [List.count_eq_zero] using hy
    have hrest : ∀ x ∈ ys, ys.count x = 1 := by
      intro x hx
      have := h x (List.mem_cons_of_mem y hx)
      by_cases hxy : y = x
      · subst hxy; exact absurd hx hn
      · simpa [List.count_cons, hxy] using this
    rw [dedup, ih hrest, remove_of_not_mem y ys hn]

/-- `distinct` counts what the deduplicator keeps. -/
theorem distinct_eq (xs : List Nat) (hfresh : ∀ x ∈ xs, xs.count x = 1) :
    distinct xs = (dedup xs).length := by
  rw [dedup_of_fresh xs hfresh]
  rfl

/-- A log never holds more distinct events than deliveries. -/
theorem distinct_le (xs : List Nat) : distinct xs ≤ xs.length := Nat.le_refl _

end Distinct
