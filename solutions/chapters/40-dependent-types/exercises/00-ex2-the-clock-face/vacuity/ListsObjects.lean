-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (AUTHORING §7.10): with `MovesEveryHour f` replaced by `f = tick`, the statement
-- no longer follows from its meaning. The hour across the face moves every hour somewhere else,
-- yet it is not `tick`. The hidden check `use_tick_ne` refuses this variant in grading too.
theorem ClockTick.refute_lists_meaning :
    ¬ ((∀ h : Fin 12, (⟨(h.val + 6) % 12, Nat.mod_lt _ (by decide)⟩ : Fin 12) ≠ h) →
      ClockTick.MovesEveryHour (fun h => ⟨(h.val + 6) % 12, Nat.mod_lt _ (by decide)⟩)) := by
  intro h
  have e := congrFun (h (by decide)) 0
  revert e
  decide
