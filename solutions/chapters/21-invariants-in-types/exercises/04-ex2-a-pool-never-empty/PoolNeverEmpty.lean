-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PoolNeverEmpty
Core 21-04-ex2. The edge service keeps its backends in a pool that cannot be empty: a first
backend, then a list of the others. When a second data centre comes online, its pool is merged
into the first. You write the merge, `NonEmptyList.append`, and prove three facts about it. The
file says nothing about health checks, weights or duplicate addresses.
-/
namespace PoolNeverEmpty

/-- A list with at least one item: `head`, then the list `tail` of the others. There is no way to
write an empty one. Used here for a pool of backend addresses. -/
structure NonEmptyList (α : Type) where
  head : α
  tail : List α
  deriving Repr

/-- The items as a plain list, `head` first. -/
def NonEmptyList.toList {α : Type} (xs : NonEmptyList α) : List α :=
  xs.head :: xs.tail

/-- The first item; no `Option` and no default value are needed. -/
def NonEmptyList.first {α : Type} (xs : NonEmptyList α) : α :=
  xs.head

/-- Merge two pools: the items of `xs`, then the items of `ys`, in order. The result must be a
`NonEmptyList` again: which item becomes its `head`? -/
-- >>> GAP s1 (core): the items of `xs`, then the items of `ys`, as one non-empty list.
def NonEmptyList.append {α : Type} (xs ys : NonEmptyList α) : NonEmptyList α :=
  { head := xs.head, tail := xs.tail ++ ys.toList }
-- <<< GAP s1

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- Two pools merged, written out. -/
theorem append_two_pools :
    NonEmptyList.append ⟨"10.0.0.1", ["10.0.0.2"]⟩ ⟨"10.0.1.1", []⟩ =
      ⟨"10.0.0.1", ["10.0.0.2", "10.0.1.1"]⟩ := by
  -- >>> GAP g1 (core): both sides compute to the same pool.
  rfl
  -- <<< GAP g1

/-- A one-backend pool merged with a pool of two. -/
theorem append_one_pool :
    NonEmptyList.append ⟨"10.0.0.1", []⟩ ⟨"10.0.1.1", ["10.0.1.2"]⟩ =
      ⟨"10.0.0.1", ["10.0.1.1", "10.0.1.2"]⟩ := by
  -- >>> GAP g2 (core): both sides compute to the same pool.
  rfl
  -- <<< GAP g2

/-- Merging, then listing, is listing each pool and joining the lists. -/
theorem toList_append {α : Type} (xs ys : NonEmptyList α) :
    (xs.append ys).toList = xs.toList ++ ys.toList := by
  -- >>> GAP g3 (core): unfold the definitions until both sides are the same list.
  rfl
  -- <<< GAP g3

/-- The merged pool has as many backends as the two pools together. -/
theorem length_append {α : Type} (xs ys : NonEmptyList α) :
    (xs.append ys).toList.length = xs.toList.length + ys.toList.length := by
  -- >>> GAP g4 (core): count the backends on each side.
  rw [toList_append]
  simp
  -- <<< GAP g4

/-- A pool always holds at least one backend: the shape, stated as a fact `omega` can use. -/
theorem toList_length_pos {α : Type} (xs : NonEmptyList α) : 0 < xs.toList.length := by
  -- >>> GAP g5 (core): open `toList`, then count.
  unfold NonEmptyList.toList
  simp
  -- <<< GAP g5

/-- Merging another pool always adds at least one backend. Would this hold for plain lists? -/
theorem length_lt_append {α : Type} (xs ys : NonEmptyList α) :
    xs.toList.length < (xs.append ys).toList.length := by
  -- >>> GAP g6 (core): the merged pool is longer, because `ys` is never empty.
  have := toList_length_pos ys
  rw [length_append]
  omega
  -- <<< GAP g6

end PoolNeverEmpty
