-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The swapped arguments `Covers (s k) t` ("some timeout is covered by every wait"): t = 0 works
-- for every schedule, so the kill `not_bounded_backoff` is false.
∃ t : Nat, ∀ k : Nat, Covers (s k) t
theorem refute_not_bounded_backoff : ¬ ¬ Timeouts.Bounded Timeouts.backoff :=
  fun h => h ⟨0, fun _ => Nat.zero_le _⟩
