-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrecedenceTooHigh
Lesson 43-02: the congruence notation declared at precedence `max`, the highest level, instead
of 50, then used in the statement `10 + 7 ≡ 5 [MOD 12]`. The sidecar
`PrecedenceTooHigh.check.toml` records what Lean reports.
-/
namespace PrecedenceTooHigh

/-- `a` and `b` leave the same remainder when divided by `n`. -/
def ModEq (n a b : Nat) : Prop := a % n = b % n

notation:max a " ≡ " b " [MOD " n "]" => ModEq n a b

theorem seventeen_mod : 10 + 7 ≡ 5 [MOD 12] := rfl

end PrecedenceTooHigh
