-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# KeepSuggestion
Warm-up for lesson 45-01: ask the local baseline, read what it proposes, and keep a proof you can
read. The goal is a law of the scoreboard: the total of two boards put end to end is the sum of
their totals. `try?` is a search tool that runs on your machine; the check refuses it in the
answer, so the proof you hand in is the one you chose.
-/
namespace KeepSuggestion

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- The total of two boards put end to end is the sum of their totals. -/
theorem total_append (xs ys : List Nat) : total (xs ++ ys) = total xs + total ys := by
  -- >>> GAP g1 (warm-up): a proof you chose from try?'s list and can read, with try? deleted.
  fun_induction total xs <;> grind [total]
  -- <<< GAP g1

end KeepSuggestion
