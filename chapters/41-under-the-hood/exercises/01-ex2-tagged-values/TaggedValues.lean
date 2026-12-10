-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TaggedValues
Core 41-01-ex2 (code lens). A value with a number attached: a version, a request id, a line
number. `Tagged` is written once for every floor of the universe tower, so it can hold data and
proofs alike. You write `Tagged.map`, then state and prove what it does. Nothing here models where
tags come from or whether two tags must differ.
-/
namespace TaggedValues

universe u

/-- A value of type `α` with a number attached. `α` may live on any floor: `Sort u` ranges over
`Prop`, `Type`, `Type 1` and the rest. -/
structure Tagged (α : Sort u) where
  tag : Nat
  val : α

/-- A structure that stores a type as one of its fields, as in lesson 41-01's `Box`. -/
structure Box where
  carrier : Type
  val : carrier

/-- A box that holds the type `Nat` and the number 3. -/
def natBox : Box := ⟨Nat, 3⟩

/-- Apply `f` to the value and keep the tag as it was. -/
-- >>> GAP s1 (core): `Tagged.map`, from its docstring.
def Tagged.map {α β : Sort u} (f : α → β) (t : Tagged α) : Tagged β :=
  sorry -- GAP
-- <<< GAP s1

/-- `map` used one floor down: the value is a proof of `2 + 2 = 4`. -/
theorem proof_tag : (Tagged.map (fun h : 2 + 2 = 4 => h) ⟨7, rfl⟩).tag = 7 := by
  -- >>> GAP g1 (core): the tag after `map`, on a proof.
  sorry -- GAP
  -- <<< GAP g1

/-- `map` used one floor up: the value is a box that holds a type. -/
theorem box_tag : (Tagged.map (fun b : Box => b) ⟨2, natBox⟩).tag = 2 := by
  -- >>> GAP g2 (core): the tag after `map`, on a box.
  sorry -- GAP
  -- <<< GAP g2

-- >>> GAP helpers (core): your lemmas, and the theorems `map_tag` and `map_id` the README names.
-- <<< GAP helpers

end TaggedValues
