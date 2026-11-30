-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Workbench
Your first file in the editor. Lean runs the `#eval` line as soon as the file is open; you read
its answer in the Infoview and type that number into the gap. You write no proof.
-/
namespace Workbench

/-- `isPrime n` is `true` when `n` is at least 2 and no number from 2 to `n - 1` divides it.
It tries every candidate, so it is slow for large `n` and fine for the numbers in this file. -/
def isPrime (n : Nat) : Bool :=
  2 ≤ n && ((List.range n).drop 2).all (fun d => n % d != 0)

/-- Euler's polynomial, n² + n + 41, from lesson 00-01. -/
def euler (n : Nat) : Nat := n * n + n + 41

-- Put your cursor at the end of this line and read the Infoview. Do not change it.
#eval ((List.range 200).filter (fun n => isPrime (euler n))).length

/-- The number the Infoview shows for the `#eval` line above. -/
def infoviewAnswer : Nat :=
  -- >>> GAP g1 (warm-up): the number the Infoview shows for the #eval line above, a natural number (0, 1, 2, …)
  sorry -- GAP
  -- <<< GAP g1

end Workbench
