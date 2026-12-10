-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
Checkpoint CP4, mathematics variant, Part B: the contract a research group handed to three
proving agents. A contract is a Lean file of definitions and statements with `sorry` in place of
every proof. This is course text: it is what was agreed.

A sequence that repeats every `p` places also repeats every multiple of `p` places, and each of its
terms equals one of its first `p` terms. The agent proves the two theorems. `Repeats` is the group's
definition, copied here unchanged; a reply must keep it as it is.

Not allowed in a reply: `sorry`, a declared `axiom`, `native_decide` or `decide +native`, and any
axiom beyond `propext`, `Classical.choice` and `Quot.sound`.
-/
namespace RepeatsContract

/-- `Repeats a p`: every term of `a` comes back `p` places later. -/
def Repeats (a : Nat → Nat) (p : Nat) : Prop := ∀ n, a (n + p) = a n

/-- A sequence that repeats every `p` places repeats every `k * p` places. -/
theorem repeats_mul (a : Nat → Nat) (p : Nat) (h : Repeats a p) (k : Nat) : Repeats a (k * p) :=
  sorry

/-- Each term of a sequence that repeats every `p` places equals the term at its remainder on
division by `p`. -/
theorem repeats_mod (a : Nat → Nat) (p : Nat) (h : Repeats a p) (n : Nat) :
    a n = a (n % p) := sorry

end RepeatsContract
