-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SomeoneCanView
Core item for lesson 06-03, code lens. The share policy over users: editors can edit
(`editorRule`), and whoever can edit can view (`viewRule`). Some user is an editor (`h`). Show
that it is not the case that nobody can view. The users and the rules are parameters; nothing
here runs.
-/
namespace SomeoneCanView

/-- Some user is an editor, so not every user is unable to view. `intro hall` is supplied: it
assumes that nobody can view, and leaves the goal `False`. -/
theorem editor_means_someone_views (User : Type) (editor canEdit canView : User → Prop)
    (editorRule : ∀ u, editor u → canEdit u) (viewRule : ∀ u, canEdit u → canView u)
    (h : ∃ u, editor u) : ¬ ∀ u, ¬ canView u := by
  intro hall
  -- >>> GAP g1 (core): the goal is False; open h, then make hall clash at its user.
  obtain ⟨u, hu⟩ := h
  exact hall u (viewRule u (editorRule u hu))
  -- <<< GAP g1

/-- Witness: `editor_means_someone_views` with natural numbers as users, where a user is an
editor, can edit and can view exactly when it is below 5; the box is built from user 0. -/
theorem editor_means_someone_views_witness : ¬ ∀ u : Nat, ¬ u < 5 :=
  editor_means_someone_views Nat (fun u => u < 5) (fun u => u < 5) (fun u => u < 5)
    (fun _ h => h) (fun _ h => h) ⟨0, by decide⟩

end SomeoneCanView
