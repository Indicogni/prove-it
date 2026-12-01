-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvInductOnNumber
The claim of `ev_double` again: every number built by the rules of `Ev` is twice some number.
This time the induction is on the number `n`, not on the proof `h`. Read the step case: what does
the induction hypothesis ask for, and what do you hold? The `sorry` marks where the proof cannot
go on.
-/
namespace EvInductOnNumber

/-- Evenness as rules: 0 is even, and if `n` is even then so is `n + 2`. -/
inductive Ev : Nat → Prop where
  | zero : Ev 0
  | add_two (n : Nat) (h : Ev n) : Ev (n + 2)

theorem ev_double_on_n (n : Nat) (h : Ev n) : ∃ k, n = 2 * k := by
  induction n with -- @at s1 -- @safe
  | zero => exact ⟨0, by rfl⟩ -- @at s2 -- @safe
  | succ m ih =>
    sorry -- @at stuck

end EvInductOnNumber
