-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrongSide
Lesson 05-02's error: the disjunction swap with the side picked wrongly in the first case.
`left` itself succeeds; the mistake surfaces one line later, at `exact`, where the types
disagree. The sidecar `WrongSide.check.toml` expects the type mismatch.
-/
namespace WrongSide

theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by
  intro h
  rcases h with hp | hq
  · left
    exact hp
  · left
    exact hq

end WrongSide
