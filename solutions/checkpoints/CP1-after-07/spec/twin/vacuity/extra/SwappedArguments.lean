-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The swapped arguments `Bounds (u n) b`: b = 0 works for every sequence, so the kill
-- `not_bounded_a` is false.
∃ b : Nat, ∀ n : Nat, Bounds (u n) b
theorem refute_not_bounded_a : ¬ ¬ Sequences.Bounded Sequences.a :=
  fun h => h ⟨0, fun _ => Nat.zero_le _⟩
