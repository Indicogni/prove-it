-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PairedTickets
Rep 10: `cases` and `induction` on a hypothesis built by rules. A theatre sells tickets for its
couples' evening in pairs only. `Paired n` says that `n` tickets can be sold that way: by the rule
`none` for no tickets, and by the rule `two` for two more than a number that can.
-/
namespace PairedTickets

/-- `n` tickets can be sold in pairs: none, or two more than a number that can. -/
inductive Paired : Nat → Prop
  | none : Paired 0
  | two (n : Nat) : Paired n → Paired (n + 2)

/-- One ticket cannot be sold in pairs. -/
theorem not_paired_one : ¬ Paired 1 := by
  -- >>> GAP g1 (rep): ask which rule could have built `Paired 1`.
  intro h
  cases h
  -- <<< GAP g1

/-- If `n + 2` tickets can be sold in pairs, so can `n`. -/
theorem paired_of_add_two (n : Nat) (h : Paired (n + 2)) : Paired n := by
  -- >>> GAP g2 (rep): the last rule used must be `two`; take its premise.
  cases h with
  | two _ h' => exact h'
  -- <<< GAP g2

/-- A number of tickets sold in pairs is even. -/
theorem paired_even (n : Nat) (h : Paired n) : n % 2 = 0 := by
  -- >>> GAP g3 (rep): induction on how `h` was built.
  induction h with
  | none => rfl
  | two m _ ih => omega
  -- <<< GAP g3

/-- `paired_of_add_two` applies to six tickets. -/
theorem paired_of_add_two_witness : Paired 4 :=
  paired_of_add_two 4 (Paired.two 4 (Paired.two 2 (Paired.two 0 Paired.none)))

/-- `paired_even` applies to four tickets. -/
theorem paired_even_witness : 4 % 2 = 0 := paired_even 4 (Paired.two 2 (Paired.two 0 Paired.none))

end PairedTickets
