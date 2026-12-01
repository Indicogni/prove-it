-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SomeoneCanEdit
Read-the-state item 06-04-st. Some user is an owner, and every owner can edit, so some user can
edit. `demos/WitnessBeforeBox.lean` tries this and gets stuck; read its step list first. Then
prove the statement here. The statement is supplied; there is no `guest` to pick.
-/
namespace SomeoneCanEdit

theorem someone_can_edit (User : Type) (owner canEdit : User → Prop)
    (rule : ∀ u, owner u → canEdit u) (h : ∃ u, owner u) : ∃ u, canEdit u := by
  -- >>> GAP g1 (read-state): prove that some user can edit.
  obtain ⟨u, hu⟩ := h
  exact ⟨u, rule u hu⟩
  -- <<< GAP g1

/-- Witness: users are numbers, user 3 is the owner, and users 3 and 4 can edit. The rule holds
because an owner is user 3, and the owner exists: user 3. -/
theorem someone_can_edit_witness : ∃ u : Nat, u = 3 ∨ u = 4 :=
  someone_can_edit Nat (fun u => u = 3) (fun u => u = 3 ∨ u = 4) (fun _ hu => Or.inl hu)
    ⟨3, by rfl⟩

end SomeoneCanEdit
