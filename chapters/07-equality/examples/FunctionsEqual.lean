-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FunctionsEqual
Lesson 07-04's worked file and the model for its Proof Theater. Each goal hides an equation
behind a binder: `fun x =>`, `∀ x,`, or the `fun` handed to `List.map`. What has to happen before
`rw` can reach it? Core `Nat` and `List Nat` only.
-/
namespace FunctionsEqual

/-- Two functions on `Nat`: add zero in front of the input, or return the input. Equal? -/
theorem zero_add_fun : (fun x : Nat => 0 + x) = (fun x => x) := by
  funext x -- @at b1 -- @safe
  rw [Nat.zero_add] -- @at b2 -- @safe

/-- The same equation behind `∀ x,`: here the variable is named by `intro`. -/
theorem zero_add_all : ∀ x : Nat, 0 + x = x := by
  intro x -- @at b3 -- @safe
  rw [Nat.zero_add] -- @at b4 -- @safe

/-- The doubling sequence: the sequence `2 * n` and the sequence `n + n`, term by term. -/
theorem double_seq : (fun n : Nat => 2 * n) = (fun n => n + n) := by
  funext n -- @at d1 -- @safe
  rw [Nat.two_mul] -- @at d2 -- @safe

/-- The price map: multiplying every price by one leaves the list of prices as it was. -/
theorem price_map (prices : List Nat) :
    prices.map (fun p => p * 1) = prices.map (fun p => p) := by
  have hf : (fun p : Nat => p * 1) = (fun p => p) := by -- @at p1 -- @choice
    funext p -- @at p2 -- @safe
    rw [Nat.mul_one] -- @at p3 -- @safe
  rw [hf] -- @at p4 -- @safe

end FunctionsEqual
