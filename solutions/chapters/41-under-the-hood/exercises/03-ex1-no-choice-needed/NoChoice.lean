-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NoChoice
Warm-up 41-03-ex1. Three statements, each to be proved without `Classical.choice`: the item admits
only `propext` and `Quot.sound` in a footprint. One of the three needs no axiom at all, one needs
propositional extensionality, one needs function extensionality. Which is which?
-/
namespace NoChoice

/-- Excluded middle can never be refuted: for every `p`, the statement "`p ∨ ¬p` is false" is
itself false. What can you do with a refutation of `p ∨ ¬p` once you have it in hand? -/
theorem not_not_em (p : Prop) : ¬¬(p ∨ ¬p) := by
  -- >>> GAP g1 (warm-up): assume the refutation, then feed it a disjunction.
  intro h
  apply h
  right
  intro hp
  apply h
  left
  exact hp
  -- <<< GAP g1

/-- The restatement rule on `∨`: whatever property `P` says about `a ∨ b`, it says about
`b ∨ a`. `P` could be anything, so no step can look inside it. -/
theorem restate_or (P : Prop → Prop) (a b : Prop) (h : P (a ∨ b)) : P (b ∨ a) := by
  -- >>> GAP g2 (warm-up): make the two propositions equal, then move `h` across.
  have e : (a ∨ b) = (b ∨ a) := by
    apply propext
    constructor
    · intro hab
      rcases hab with ha | hb
      · right
        exact ha
      · left
        exact hb
    · intro hba
      rcases hba with hb | ha
      · right
        exact hb
      · left
        exact ha
  rw [← e]
  exact h
  -- <<< GAP g2

/-- The refactor rule on a counter step: whatever property `P` says about `fun n => n + 1`, it
says about `fun n => 1 + n`. -/
theorem refactor_add (P : (Nat → Nat) → Prop) (h : P (fun n => n + 1)) :
    P (fun n => 1 + n) := by
  -- >>> GAP g3 (warm-up): make the two functions equal, then move `h` across.
  have e : (fun n : Nat => n + 1) = (fun n => 1 + n) := by
    funext n
    omega
  rw [← e]
  exact h
  -- <<< GAP g3

/-- Witness: `restate_or` with `P` the identity property, on a true disjunction. -/
theorem restate_or_witness : 2 = 3 ∨ 1 = 1 :=
  restate_or (fun q => q) (1 = 1) (2 = 3) (Or.inl rfl)

/-- Witness: `refactor_add` with the property "sends 4 to 5". -/
theorem refactor_add_witness : (fun n : Nat => 1 + n) 4 = 5 :=
  refactor_add (fun f => f 4 = 5) rfl

end NoChoice
