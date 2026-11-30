-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotBasics
Warm-up for lesson 05-03: `¬p` is `p → False`. Prove a negation by assuming `p` and reaching
`False`; use a negation by giving it a proof of `p`. Bare propositions only; no rule about any
system.
-/
namespace NotBasics

/-- Worked: to prove `¬¬p`, assume `hnp : ¬p` and feed it `hp`. That gives `False`. -/
theorem not_not_intro (p : Prop) (hp : p) : ¬¬p := by
  intro hnp
  exact hnp hp

/-- Faded: the same two moves. `¬p` unfolds to `p → False`, so `intro hp` comes first. -/
theorem not_of_to_false (p : Prop) (h : p → False) : ¬p := by
  intro hp
  -- >>> GAP g1 (warm-up): the goal is False; finish as the worked proof does.
  sorry -- GAP
  -- <<< GAP g1

/-- Faded: the goal is switched to `False` for you. -/
theorem anything_of_clash (p q : Prop) (hp : p) (hnp : ¬p) : q := by
  exfalso
  -- >>> GAP g2 (warm-up): the goal is False; finish as the worked proof does.
  sorry -- GAP
  -- <<< GAP g2

/-- Witnesses: each theorem applied at concrete values, one `decide` per hypothesis.
`anything_of_clash` has clashing hypotheses on purpose, so no case satisfies them. -/
theorem not_not_intro_witness : ¬¬True :=
  not_not_intro True (by decide)

theorem not_of_to_false_witness : ¬False :=
  not_of_to_false False (by decide)

end NotBasics
