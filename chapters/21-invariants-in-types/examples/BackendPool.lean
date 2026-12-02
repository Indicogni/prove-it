-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BackendPool
Lesson 21-04. The edge service needs at least one backend to send a request to. Here the pool
has a shape with no empty value: a first backend, then a list of the others. What does reading
its first backend return, compared with the first item of a plain list? The file says nothing
about health checks or about how the pool is loaded from configuration.
-/
namespace BackendPool

/-- A list with at least one item: `head`, then the list `tail` of the others. There is no way
to write an empty one. Used here for a pool of backend addresses; it leaves out ordering and
duplicates. -/
structure NonEmptyList (α : Type) where
  head : α
  tail : List α
  deriving Repr

/-- The items as a plain list, `head` first. -/
def NonEmptyList.toList {α : Type} (xs : NonEmptyList α) : List α :=
  xs.head :: xs.tail

/-- The first item. It needs no `Option` and no default value: what would it return for an
empty pool? -/
def NonEmptyList.first {α : Type} (xs : NonEmptyList α) : α :=
  xs.head

/-- A pool of two backends. -/
def pool : NonEmptyList String := { head := "10.0.0.1:8080", tail := ["10.0.0.2:8080"] }

/-- info: "10.0.0.1:8080" -/
#guard_msgs in
#eval pool.first

/-- info: some "10.0.0.1:8080" -/
#guard_msgs in
#eval pool.toList.head?

/-- info: none -/
#guard_msgs in
#eval ([] : List String).head?

/-- A pool always holds at least one backend. Which field makes the list non-empty? -/
theorem length_pos {α : Type} (xs : NonEmptyList α) : 0 < xs.toList.length := by
  unfold NonEmptyList.toList -- @at p1
  simp -- @at p2

end BackendPool
