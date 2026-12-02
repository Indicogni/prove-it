-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PoolMax
Mixed item for chapter 21. The edge service gives each backend a weight: how many requests of a
round it takes. To scale the weights, it needs the largest one, and its pool of weights is never
empty. Prove that `maxOf` returns a weight of the pool that is at least every weight in it. The
file says nothing about how weights are chosen or how a round uses them.
-/
namespace PoolMax

/-- A list with at least one item: `head`, then the list `tail` of the others. Used here for the
weights of a backend pool. -/
structure NonEmptyList (α : Type) where
  head : α
  tail : List α
  deriving Repr

/-- The items as a plain list, `head` first. -/
def NonEmptyList.toList {α : Type} (xs : NonEmptyList α) : List α :=
  xs.head :: xs.tail

/-- The largest of `acc` and the items of the list, scanning from the front: `acc` holds the
largest seen so far. -/
def maxFrom (acc : Nat) : List Nat → Nat
  | [] => acc
  | x :: xs => maxFrom (if acc < x then x else acc) xs

/-- The largest weight of a pool: start the scan at the first weight. -/
def maxOf (xs : NonEmptyList Nat) : Nat :=
  maxFrom xs.head xs.tail

/-- info: 7 -/
#guard_msgs in
#eval maxOf { head := 3, tail := [7, 5] }

-- >>> GAP helpers (mixed): lemmas of your own, if you want them.
/-- The scan never returns less than its start, nor less than any item it reads. -/
theorem le_maxFrom (l : List Nat) (acc : Nat) :
    acc ≤ maxFrom acc l ∧ ∀ x ∈ l, x ≤ maxFrom acc l := by
  induction l generalizing acc with
  | nil => simp [maxFrom]
  | cons y ys ih =>
    rw [maxFrom]
    split
    next hy =>
      obtain ⟨h1, h2⟩ := ih y
      constructor
      · omega
      · intro x hx
        rcases List.mem_cons.mp hx with hx | hx
        · omega
        · exact h2 x hx
    next hy =>
      obtain ⟨h1, h2⟩ := ih acc
      constructor
      · exact h1
      · intro x hx
        rcases List.mem_cons.mp hx with hx | hx
        · omega
        · exact h2 x hx

/-- The scan returns its start or one of the items it reads. -/
theorem maxFrom_mem (l : List Nat) (acc : Nat) : maxFrom acc l = acc ∨ maxFrom acc l ∈ l := by
  induction l generalizing acc with
  | nil => simp [maxFrom]
  | cons y ys ih =>
    rw [maxFrom]
    split
    next hy =>
      rcases ih y with h | h
      · right
        exact List.mem_cons.mpr (Or.inl h)
      · right
        exact List.mem_cons.mpr (Or.inr h)
    next hy =>
      rcases ih acc with h | h
      · left
        exact h
      · right
        exact List.mem_cons.mpr (Or.inr h)
-- <<< GAP helpers

/-- No weight of the pool is larger than `maxOf`. -/
theorem le_maxOf (xs : NonEmptyList Nat) : ∀ x ∈ xs.toList, x ≤ maxOf xs := by
  -- >>> GAP g1 (mixed): every weight of the pool is at most `maxOf xs`.
  intro x hx
  obtain ⟨h1, h2⟩ := le_maxFrom xs.tail xs.head
  rcases List.mem_cons.mp hx with hx | hx
  · rw [hx]
    exact h1
  · exact h2 x hx
  -- <<< GAP g1

/-- `maxOf` is one of the pool's weights, not a number made up for an empty pool. -/
theorem maxOf_mem (xs : NonEmptyList Nat) : maxOf xs ∈ xs.toList := by
  -- >>> GAP g2 (mixed): `maxOf xs` is a weight of the pool.
  rcases maxFrom_mem xs.tail xs.head with h | h
  · exact List.mem_cons.mpr (Or.inl h)
  · exact List.mem_cons.mpr (Or.inr h)
  -- <<< GAP g2

end PoolMax
