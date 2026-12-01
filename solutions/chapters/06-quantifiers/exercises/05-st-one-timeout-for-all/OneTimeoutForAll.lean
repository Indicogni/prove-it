-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OneTimeoutForAll
Read-the-state item for lesson 06-05. `demos/ConstantTimeout.lean` tried to give every request
the same timeout and got stuck. Here the requirement is stricter: every request gets a timeout
with 50 milliseconds of headroom above its cost `r`.
-/
namespace OneTimeoutForAll

-- >>> GAP g1 (read-state): introduce the request, then give a timeout that depends on it.
theorem every_request_has_headroom : ∀ r : Nat, ∃ t : Nat, r + 50 ≤ t := by
  intro r
  exact ⟨r + 50, Nat.le_refl (r + 50)⟩
-- <<< GAP g1

end OneTimeoutForAll
