-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Selftest row 374: a linter warning whose subject is on its second line. -/
namespace SimpArgs

theorem both (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  simp [hp, hq, Nat.add_comm]

end SimpArgs
