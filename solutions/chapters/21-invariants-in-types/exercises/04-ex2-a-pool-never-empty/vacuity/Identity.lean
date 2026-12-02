-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 21-04-ex2`): with `NonEmptyList.append xs ys := xs`, merging
-- drops the second pool, so `append_two_pools` is false: the merged pool must list 10.0.1.1 too.
theorem PoolNeverEmpty.refute_append_two_pools :
    ¬ PoolNeverEmpty.NonEmptyList.append ⟨"10.0.0.1", ["10.0.0.2"]⟩ ⟨"10.0.1.1", []⟩ =
      ⟨"10.0.0.1", ["10.0.0.2", "10.0.1.1"]⟩ := by
  intro h
  have := congrArg PoolNeverEmpty.NonEmptyList.tail h
  simp [PoolNeverEmpty.NonEmptyList.append] at this
