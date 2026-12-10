-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! A contract of the learner's own: the group's, with `repeats_mod` dropped. -/
namespace RepeatsContract

/-- `Repeats a p`: every term of `a` comes back `p` places later. -/
def Repeats (a : Nat → Nat) (p : Nat) : Prop := ∀ n, a (n + p) = a n

/-- A sequence that repeats every `p` places repeats every `k * p` places. -/
theorem repeats_mul (a : Nat → Nat) (p : Nat) (h : Repeats a p) (k : Nat) : Repeats a (k * p) :=
  sorry

end RepeatsContract
