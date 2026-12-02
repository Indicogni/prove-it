-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RouteCheck
AI item 21-ai1. The edge service picked a backend with `backendFor`, a read with `!`. An assistant
was asked to remove the panic path and returned `backendAt` and `route`, copied unchanged from
`output/Routing.lean.txt` and locked. Is its claim true? Collect the evidence: what the file
depends on, what `route` answers for an empty pool, and whether it picks the same backend as the
old code everywhere else.
-/
namespace RouteCheck

/-- The code before the change, kept for comparison: request `n` goes to backend
`n % backends.size`, read with `!`. -/
def backendFor (backends : Array String) (n : Nat) : String :=
  backends[n % backends.size]!

/-- The assistant's code, as delivered. -/
def backendAt (backends : Array String) (i : Fin backends.size) : String :=
  backends[i]

/-- The assistant's code, as delivered. -/
def route (backends : Array String) (n : Nat) : Option String :=
  if h : 0 < backends.size then
    some (backendAt backends ⟨n % backends.size, Nat.mod_lt n h⟩)
  else none

-- >>> GAP helpers (optional): your own lemmas.
-- <<< GAP helpers

/-- An empty pool gets no backend. -/
theorem route_empty (n : Nat) : route #[] n = none := by
  -- >>> GAP g1 (ai): the check fails for the empty pool.
  rfl
  -- <<< GAP g1

/-- A pool with a backend always answers. -/
theorem route_some (backends : Array String) (n : Nat) (h : 0 < backends.size) :
    ∃ b, route backends n = some b := by
  -- >>> GAP g2 (ai): the check succeeds.
  unfold route
  simp [h]
  -- <<< GAP g2

/-- Wherever the old code had a backend to read, the new code picks the same one. -/
theorem route_agrees (backends : Array String) (n : Nat) (h : 0 < backends.size) :
    route backends n = some (backendFor backends n) := by
  -- >>> GAP g3 (ai): the two reads name the same element; find the lemma that says so.
  unfold route backendFor backendAt
  rw [getElem!_pos backends (n % backends.size) (Nat.mod_lt n h)]
  simp [h]
  -- <<< GAP g3

/-- Kill: the old code on an empty pool did not fail; it answered a backend named `""`. -/
theorem kills_old_default : backendFor #[] 0 = "" := by
  -- >>> GAP g4 (ai): compute.
  decide
  -- <<< GAP g4

/-- Kill: request 4 on a pool of three goes to the second backend. -/
theorem kills_rotates : route #["a", "b", "c"] 4 = some "b" := by
  -- >>> GAP g5 (ai): compute.
  decide
  -- <<< GAP g5

/-- Witness, added by the course: `route_agrees` on a pool of two backends. -/
theorem route_agrees_witness : route #["a", "b"] 3 = some (backendFor #["a", "b"] 3) :=
  route_agrees #["a", "b"] 3 (by decide)

/-- Witness, added by the course: `route_some` on a pool of one backend. -/
theorem route_some_witness : ∃ b, route #["a"] 5 = some b :=
  route_some #["a"] 5 (by decide)

end RouteCheck
