-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CartLines
Rep 07: `simp only [...]`, from `simp?`. A shopping cart applies a discount to every line. A bare
`simp` closes both goals, but in a file others depend on, `simp only` with the list of lemmas it
used is stable when the library changes. Bare `simp` is switched off for this rep: find the list
with `simp?` in your editor, paste it, then delete the `simp?`.
-/
namespace CartLines

/-- The price of one line after a discount of a tenth, rounded down. -/
def discounted (p : Nat) : Nat := p - p / 10

/-- Discounting every line keeps the number of lines, even with an empty list appended. -/
theorem lines_after_discount (prices : List Nat) :
    (prices.map discounted ++ []).length = prices.length := by
  -- >>> GAP g1 (rep): the `simp only [...]` that `simp?` suggests.
  simp only [List.append_nil, List.length_map]
  -- <<< GAP g1

/-- Adding an empty list of extras changes neither the lines nor their total. -/
theorem total_of_empty_extra (prices : List Nat) : (prices ++ []).sum + 0 = prices.sum := by
  -- >>> GAP g2 (rep): the `simp only [...]` that `simp?` suggests.
  simp only [List.append_nil, Nat.add_zero]
  -- <<< GAP g2

end CartLines
