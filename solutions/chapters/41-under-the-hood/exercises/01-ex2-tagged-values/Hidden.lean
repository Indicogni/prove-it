-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). The learner states `map_tag` and `map_id` in `helpers`. The checks
-- below pin both statements at every floor `Sort u`, and pin what `map` does to the value.
namespace TaggedValues.Hidden
open TaggedValues

universe v

/-- Your `map_tag` says that mapping keeps the tag, for every `f` and every tagged value, on every
floor. -/
-- @lesson 41-01
theorem map_tag_meaning {α β : Sort v} (f : α → β) (t : Tagged α) : (t.map f).tag = t.tag := by
  first
  | exact map_tag f t
  | have _ : ∀ {α β : Type} (f : α → β) (t : Tagged α), (t.map f).tag = t.tag :=
      fun f t => map_tag f t
    fail "your `map_tag` holds for types in `Type` only: its statement is restricted to one floor of the universe tower, and the check uses it on every floor. The check, as Lean shows it:"

/-- Your `map_id` says that mapping the identity gives back the same tagged value, on every
floor. -/
-- @lesson 41-01
theorem map_id_meaning {α : Sort v} (t : Tagged α) : t.map (fun a => a) = t := by
  first
  | exact map_id t
  | have _ : ∀ {α : Type} (t : Tagged α), t.map (fun a => a) = t := fun t => map_id t
    fail "your `map_id` holds for types in `Type` only: its statement is restricted to one floor of the universe tower, and the check uses it on every floor. The check, as Lean shows it:"

/-- `map` applies the function to the value: on numbers, `n + 1` turns 4 into 5. -/
-- @lesson 41-01
theorem map_value : Tagged.map (fun n : Nat => n + 1) ⟨3, 4⟩ = ⟨3, 5⟩ := rfl

end TaggedValues.Hidden
