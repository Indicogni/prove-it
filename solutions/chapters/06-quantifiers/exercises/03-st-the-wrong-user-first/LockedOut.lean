-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LockedOut
Read-the-state item for lesson 06-03. `demos/NotEveryoneEdits.lean` tries this statement, with
an extra user `admin`, and gets stuck. Here you prove it with the moves in an order that works.
The users and the property are parameters; nothing here runs.
-/
namespace LockedOut

/-- Some user cannot edit, so not every user can edit. -/
theorem not_everyone_edits (User : Type) (canEdit : User → Prop) (h : ∃ u, ¬ canEdit u) :
    ¬ ∀ u, canEdit u := by
  -- >>> GAP g1 (read-state): prove it; open the box before you use the ∀.
  intro hall
  obtain ⟨u, hu⟩ := h
  exact hu (hall u)
  -- <<< GAP g1

/-- Witness: `not_everyone_edits` with natural numbers as users, where a user can edit when it
is above 0; the box is built from user 0, which is not above 0. -/
theorem not_everyone_edits_witness : ¬ ∀ u : Nat, u > 0 :=
  not_everyone_edits Nat (fun u => u > 0) ⟨0, Nat.lt_irrefl 0⟩

end LockedOut
