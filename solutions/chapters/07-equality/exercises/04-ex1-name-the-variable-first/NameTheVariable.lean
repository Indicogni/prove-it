-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NameTheVariable
Warm-up for lesson 07-04. Each goal hides its equation behind a binder: `fun x =>` or `∀ x,`.
Name the variable first, then rewrite. Core `Nat` only; the library facts are `Nat.mul_one` and
`Nat.add_zero` (07-02).
-/
namespace NameTheVariable

/-- Multiply the input by one, or return it: the same function. -/
theorem times_one_fun : (fun x : Nat => x * 1) = (fun x => x) := by
  -- >>> GAP g1 (warm-up): name the input, then make the two sides meet.
  funext x
  rw [Nat.mul_one]
  -- <<< GAP g1

/-- The same kind of equation behind `∀ x,`, with one more zero to remove. -/
theorem mul_one_add_zero_all : ∀ x : Nat, x * 1 + 0 = x := by
  -- >>> GAP g2 (warm-up): name the number, then rewrite until both sides are the same.
  intro x
  rw [Nat.add_zero, Nat.mul_one]
  -- <<< GAP g2

/-- Two functions that agree at every input are equal. -/
theorem ext_of_pointwise (f g : Nat → Nat) (h : ∀ x, f x = g x) : f = g := by
  -- >>> GAP g3 (warm-up): reduce the equation between functions to one input, then use h.
  funext x
  exact h x
  -- <<< GAP g3

/-- Witness: `ext_of_pointwise` at `f := fun x => x + 0` and `g := fun x => x`, which agree at
every input by `Nat.add_zero`. -/
theorem ext_of_pointwise_witness : (fun x : Nat => x + 0) = (fun x => x) :=
  ext_of_pointwise (fun x => x + 0) (fun x => x) Nat.add_zero

end NameTheVariable
