-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrongSide
Selftest demo: the `or_swap` proof with the sides picked the wrong way round, kept for its
error message. Its sidecar `WrongSide.check.toml` expects that error.
-/
namespace WrongSide

theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by
  intro h -- @at s1
  rcases h with hp | hq -- @at s2
  · left -- @at s3
    exact hp -- @at s4
  · right -- @at s5
    exact hq -- @at s6

end WrongSide
