-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotationBeforeOmega
Lesson 43-01: a congruence written with notation, and `omega` asked to prove it twice: once as
written, once after the definition behind the notation is unfolded. The sidecar
`NotationBeforeOmega.check.toml` records what Lean reports.
-/
namespace NotationBeforeOmega

/-- `a` and `b` leave the same remainder when divided by `n`. -/
def ModEq (n a b : Nat) : Prop := a % n = b % n

/-- `a ≡ b [MOD n]` is read "a is congruent to b modulo n". -/
notation:50 a " ≡ " b " [MOD " n "]" => ModEq n a b

theorem as_written (k : Nat) : 12 * k + 17 ≡ 5 [MOD 12] := by
  omega

theorem unfolded (k : Nat) : 12 * k + 17 ≡ 5 [MOD 12] := by
  unfold ModEq
  omega

end NotationBeforeOmega
