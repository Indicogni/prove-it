-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! A teammate's attempt (selftest): it stops at a `sorry`. -/
namespace Attempt

theorem attempt (p : Prop) (hp : p) : p ∧ p := by
  constructor
  · exact hp
  · sorry

end Attempt
