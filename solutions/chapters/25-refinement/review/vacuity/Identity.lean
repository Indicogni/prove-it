-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (AUTHORING §7.10): with `put` replaced by the identity (a write that changes nothing),
-- the locked `view_put` is false: after `put "a" "1"` on the empty store the model has "1" under
-- "a", and the unchanged empty store has nothing.
theorem CachedStore.refute_view_put :
    ¬ ∀ (s : CachedStore.CachedStore) (k v : String),
      (s.put k v).view = s.view.put k v := by
  intro h
  have ha := congrFun (h CachedStore.CachedStore.empty "a" "1") "a"
  exact absurd ha (by decide)
