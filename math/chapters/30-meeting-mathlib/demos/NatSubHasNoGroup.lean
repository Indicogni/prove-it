-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# NatSubHasNoGroup
Lessons 30-04 and 30-05: `sub_nonneg` turns `0 ≤ a - b` into `b ≤ a`. Used on integers, and on
natural numbers, where subtraction stops at zero. What does Lean say in each case, and is the
lemma's statement even true for natural numbers?
-/
namespace NatSubHasNoGroup

example (a b : ℤ) (h : b ≤ a) : 0 ≤ a - b := sub_nonneg.mpr h

/--
error: failed to synthesize instance of type class
  AddGroup ℕ

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
---
error: Type mismatch
  sub_nonneg.mpr h
has type
  @OfNat.ofNat ℕ 0 Zero.toOfNat0 ≤ a - b
but is expected to have type
  @OfNat.ofNat ℕ 0 (instOfNatNat 0) ≤ a - b
-/
#guard_msgs (whitespace := lax) in
example (a b : ℕ) (h : b ≤ a) : 0 ≤ a - b := sub_nonneg.mpr h

-- Another group lemma about subtraction, for exercise 30-04-ex2: what does it ask of the type?
/-- info: add_sub_cancel.{u_3} {G : Type u_3} [AddCommGroup G] (a b : G) : a + (b - a) = b -/
#guard_msgs (whitespace := lax) in
#check add_sub_cancel

-- The two sides of the iff, checked at a = 0 and b = 1.
example : (0 : ℕ) ≤ 0 - 1 ∧ ¬ ((1 : ℕ) ≤ 0) := by
  decide

end NatSubHasNoGroup
