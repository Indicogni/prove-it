-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 21-05-ex1`): with `Pool.release p := p`, a release changes
-- nothing, so `kills_three` is false: three in use must leave two, not three.
theorem ReleaseInside.refute_kills_three :
    ¬ ReleaseInside.Pool.release (⟨3, by decide⟩ : ReleaseInside.Pool 3) = ⟨2, by decide⟩ := by
  intro h
  have := congrArg ReleaseInside.Pool.inUse h
  simp [ReleaseInside.Pool.release] at this
