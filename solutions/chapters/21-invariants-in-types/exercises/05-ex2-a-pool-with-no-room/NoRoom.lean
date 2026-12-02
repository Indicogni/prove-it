-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NoRoom
Core 21-05-ex2. Two corners of the edge service: a database pool configured with no connections at
all, written once inside the type and once beside it, and the window of recent error messages,
which keeps its bound inside its type. You prove that a pool with no room never hands out a
connection, and that dropping the oldest message makes room for a new one. Nothing here models
real connections, the messages themselves, or how the window is shown to an operator.
-/
namespace NoRoom

/-- The edge service's pool of database connections, with room for `cap` of them; the invariant
lives inside the type, as the field `fits`. It models the count only. -/
structure Pool (cap : Nat) where
  inUse : Nat
  fits : inUse ≤ cap

/-- Hand out one more connection, if there is room: a pool with one more in use, or `none`. -/
def Pool.acquire {cap : Nat} (p : Pool cap) : Option (Pool cap) :=
  if h : p.inUse < cap then some ⟨p.inUse + 1, h⟩ else none

/-- The same operation beside the type, on plain numbers: the new count, or `none`. -/
def acquire (cap inUse : Nat) : Option Nat :=
  if inUse < cap then some (inUse + 1) else none

/-- The service's most recent error messages, oldest first, at most `cap` of them. The bound lives
inside the type, as the field `fits`. It models the window only, not the messages' contents. -/
structure Recent (cap : Nat) where
  events : List String
  fits : events.length ≤ cap

/-- Drop the oldest message, if there is one. It matches on `r` itself, so each branch receives
the list and its proof together. -/
def Recent.dropOldest' {cap : Nat} (r : Recent cap) : Recent cap :=
  match r with
  | ⟨[], h⟩ => ⟨[], h⟩
  | ⟨_ :: rest, h⟩ => { events := rest, fits := by simp at h; omega }

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- Inside the type: a pool configured with no connections never hands one out. -/
theorem acquire_none_of_zero (cap : Nat) (h : cap = 0) (p : Pool cap) : p.acquire = none := by
  -- >>> GAP g1 (core): a pool with room for none; the capacity also sits in the type of `p`.
  subst h
  unfold Pool.acquire
  simp
  -- <<< GAP g1

/-- Beside the type: with a capacity of zero, `acquire` never hands out a connection. -/
theorem acquire_zero (inUse : Nat) : acquire 0 inUse = none := by
  -- >>> GAP g2 (core): open `acquire` and decide its `if`.
  unfold acquire
  simp
  -- <<< GAP g2

/-- After the oldest message of a non-empty window is dropped, a new one fits. -/
theorem dropOldest_room {cap : Nat} (r : Recent cap) (h : r.events ≠ []) :
    (r.dropOldest').events.length < cap := by
  -- >>> GAP g3 (core): take `r` apart into its list and its proof, then one case per list shape.
  rcases r with ⟨_ | ⟨oldest, rest⟩, hfits⟩
  · contradiction
  · simp at hfits
    simp [Recent.dropOldest']
    omega
  -- <<< GAP g3

/-- Witness: `acquire_none_of_zero` on a real pool with no connections. -/
theorem acquire_none_of_zero_witness : (⟨0, by decide⟩ : Pool 0).acquire = none :=
  acquire_none_of_zero 0 rfl ⟨0, by decide⟩

/-- Witness: `dropOldest_room` on a real window of one message, in a window of one. -/
theorem dropOldest_room_witness :
    (Recent.dropOldest' (⟨["refused"], by decide⟩ : Recent 1)).events.length < 1 :=
  dropOldest_room ⟨["refused"], by decide⟩ (by decide)

end NoRoom
