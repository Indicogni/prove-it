-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideHook
The chapter 44 hook. `decide` settles a claim about every pair of Booleans. Ask it the same
question about propositions, `p ∧ q → q ∧ p`, and it refuses twice, for two different reasons.
What does each refusal say is missing? Then open `Classical`, which makes an instance for every
proposition available, and ask again: what does `decide` find, and why can it still not answer?
-/
namespace DecideHook

/-- Swapping the sides of a Boolean "and", for all four pairs of values. -/
theorem band_swap : ∀ p q : Bool, (p && q) = (q && p) := by
  decide

/--
error: failed to synthesize
  Decidable (∀ (p q : Prop), p ∧ q → q ∧ p)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
example : ∀ p q : Prop, p ∧ q → q ∧ p := by
  decide

/--
error: Expected type must not contain free variables
  p ∧ q → q ∧ p

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
example (p q : Prop) : p ∧ q → q ∧ p := by
  decide

-- With `Classical` open, instance search finds `Classical.propDecidable`. Can `decide` run it?
/--
error: Tactic `decide` failed to reduce
  @decide (∀ (p q : Prop), p ∧ q → q ∧ p) (propDecidable (∀ (p q : Prop), p ∧ q → q ∧ p))
to `true` or `false`.

After unfolding the instance `propDecidable`, reduction got stuck at
  choice ⋯

Hint: Reduction got stuck on `choice`, which indicates that a `Decidable` instance is defined using classical reasoning, proving an instance exists rather than giving a concrete construction. The `decide` tactic works by evaluating a decision procedure via reduction, and it cannot make progress with such instances. This can occur due to the `open scoped Classical` command, which enables the instance `propDecidable`.
-/
#guard_msgs in
open Classical in
example : ∀ p q : Prop, p ∧ q → q ∧ p := by
  decide

end DecideHook
