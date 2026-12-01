-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BuildThePair
Warm-up 03-02-ex1. Two worked proofs written as values: a pair of two proofs, and a function that
hands back the proof it is given. The two theorems after each are yours. The letters `p` and `q`
stand for any statements; nothing here says that either of them holds.
-/
namespace BuildThePair

/-- Worked proof: a proof of `p ∧ q` is a pair, a proof of `p` first and a proof of `q` second.
It is an `example`, a proof without a name. Read it before `swapped`. -/
example (p q : Prop) (hp : p) (hq : q) : p ∧ q := ⟨hp, hq⟩

/-- The same two proofs; the goal names `q` first. -/
theorem swapped (p q : Prop) (hp : p) (hq : q) : q ∧ p :=
  -- >>> GAP g1 (warm-up): build the pair the goal asks for, in the goal's order.
  sorry -- GAP
  -- <<< GAP g1

/-- Worked proof: a proof of `p ∧ q → p ∧ q` is a function. Given a proof `h` of `p ∧ q`, it
hands `h` back. Read it before `keep`. -/
example (p q : Prop) : p ∧ q → p ∧ q := fun h => h

/-- Any statement implies itself. -/
theorem keep (p : Prop) : p → p :=
  -- >>> GAP g2 (warm-up): write the function that takes a proof of p and returns a proof of p.
  sorry -- GAP
  -- <<< GAP g2

/-- Witness for `swapped`: the theorem itself at `p := True` and `q := True`, with `trivial`, the
proof of `True`, for each hypothesis. -/
theorem swapped_witness : True ∧ True :=
  swapped True True trivial trivial

end BuildThePair
