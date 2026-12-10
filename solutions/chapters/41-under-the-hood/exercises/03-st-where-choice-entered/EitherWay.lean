-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EitherWay
Read-the-state item 41-03-st. A batch holds `n` records, and the count is even whether a feature
flag is on or off. A teammate proved it by splitting on the flag. Read the states of that proof,
find the step that brought `Classical.choice` into its footprint, answer in `ANSWERS.toml`, then
prove the same statement again with no choice. The file models a count only; the flag is any
proposition at all.
-/
namespace EitherWay

/-- The teammate's proof: split on whether the flag is on. -/
theorem even_either_way_split (flag : Prop) (n : Nat) (hon : flag → n % 2 = 0)
    (hoff : ¬flag → n % 2 = 0) : n % 2 = 0 := by
  by_cases hf : flag -- @at r1
  · exact hon hf -- @at r2
  · exact hoff hf -- @at r3

/-- The same statement. This item admits only `propext` and `Quot.sound` in its footprint. -/
theorem even_either_way (flag : Prop) (n : Nat) (hon : flag → n % 2 = 0)
    (hoff : ¬flag → n % 2 = 0) : n % 2 = 0 := by
  -- >>> GAP g1 (read-state): the same result, split on a condition Lean can decide.
  by_cases hn : n % 2 = 0
  · exact hn
  · exfalso
    have hnot : ¬flag := by
      intro hf
      exact hn (hon hf)
    exact hn (hoff hnot)
  -- <<< GAP g1

/-- Witness: `even_either_way` for a batch of 4 records and a flag that is on. -/
theorem even_either_way_witness : 4 % 2 = 0 :=
  even_either_way (1 = 1) 4 (fun _ => by decide) (fun _ => by decide)

end EitherWay
