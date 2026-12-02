-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# PigeonholeHook
The chapter's hook: the type of one Mathlib lemma, as `#check` prints it. Read it before you read
anything else. Which part names the pigeons, which part names the holes, and which part says
"more pigeons than holes"? The file proves nothing; it only shows the statement.
-/
namespace PigeonholeHook

/--
info: @Finset.exists_ne_map_eq_of_card_lt_of_maps_to : ∀ {α : Type u_1} {β : Type u_2} {s : Finset α}
  {t : Finset β}, t.card < s.card → ∀ {f : α → β}, Set.MapsTo f ↑s ↑t → ∃ x ∈ s, ∃ y ∈ s, x ≠ y ∧ f x = f y
-/
#guard_msgs (whitespace := lax) in
#check @Finset.exists_ne_map_eq_of_card_lt_of_maps_to

end PigeonholeHook
