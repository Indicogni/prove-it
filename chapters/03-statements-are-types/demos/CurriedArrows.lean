-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CurriedArrows
Lesson 03-04, for a fold. Prose says "if A and B, then C"; Lean usually writes `A → B → C`. How
does `A → B → C` group, and is it the same claim as `A ∧ B → C`? And are binders before the colon
the same as `∀` after it? Each comment above a command is what Lean printed, locked in by
`#guard_msgs`.
-/
namespace CurriedArrows

/-- The arrow groups to the right: `A → B → C` is `A → (B → C)`, by `rfl`. -/
theorem arrows_group (A B C : Prop) : (A → B → C) = (A → (B → C)) := rfl

/-- From the "and" form to the two-arrow form: take the two proofs, pair them, apply `h`. -/
theorem pair_to_arrows (A B C : Prop) (h : A ∧ B → C) : A → B → C :=
  fun ha hb => h ⟨ha, hb⟩

/-- From the two-arrow form to the "and" form: split the pair, feed both halves to `h`. -/
theorem arrows_to_pair (A B C : Prop) (h : A → B → C) : A ∧ B → C :=
  fun p => h p.1 p.2

/-- The chain with its numbers as binders before the colon. -/
theorem chain_binders (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ c :=
  Nat.dvd_trans hab hbc

/-- The same chain with `∀` after the colon. -/
theorem chain_forall : ∀ a b c : Nat, a ∣ b → b ∣ c → a ∣ c :=
  fun _ _ _ hab hbc => Nat.dvd_trans hab hbc

/-- info: chain_binders : ∀ (a b c : Nat), a ∣ b → b ∣ c → a ∣ c -/
#guard_msgs in
#check @chain_binders

/-- info: chain_forall : ∀ (a b c : Nat), a ∣ b → b ∣ c → a ∣ c -/
#guard_msgs in
#check @chain_forall

end CurriedArrows
