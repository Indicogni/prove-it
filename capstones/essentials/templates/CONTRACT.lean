-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT (template)
Your contract: the definitions and statements of your option, with `sorry` in place of every
proof. It is what you would hand to a teammate or a coding agent: "make these true". Anyone who
fills it in may write any proof they like, so every property you want must be in a statement.

How to use this template:
1. Copy it next to your other documents, for example to `my-proofs/capstone/CONTRACT.lean`.
2. Delete the section of the option you did not choose.
3. Read every statement once more and ask: could someone fill this in with a wrong `sort`, or a
   wrong sum, and still prove everything? If yes, the contract needs another statement.
   `MEMO.md` asks you to write down your answer.
4. Check that it elaborates: `./prove axioms <your copy>` lists every theorem with `sorryAx`,
   and nothing else.
-/

/-! ## Option (a): a sort -/
namespace ContractSort

open List

/-- `Sorted xs`: the list is in non-decreasing order. -/
inductive Sorted : List Nat → Prop
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) : x ≤ y → Sorted (y :: rest) → Sorted (x :: y :: rest)

/-- The function the implementer must write. -/
def sort (xs : List Nat) : List Nat := sorry

/-- The output is in order. -/
theorem sort_sorted (xs : List Nat) : Sorted (sort xs) := sorry

/-- The output holds the same elements as the input, as many times each. -/
theorem sort_perm (xs : List Nat) : sort xs ~ xs := sorry

end ContractSort

/-! ## Option (b): sums -/
namespace ContractSums

/-- 2 to the power `n`, by repeated doubling. -/
def pow2 : Nat → Nat
  | 0 => 1
  | n + 1 => 2 * pow2 n

/-- The functions the implementer must write: `1 + 2 + … + pow2 n`, `1 + 4 + … + (3 * n + 1)`,
and the first `n` odd numbers added up. -/
def geo (n : Nat) : Nat := sorry
def stepSum (n : Nat) : Nat := sorry
def oddSum (n : Nat) : Nat := sorry

theorem geo_closed (n : Nat) : geo n + 1 = pow2 (n + 1) := sorry
theorem stepSum_closed (n : Nat) : 2 * stepSum n = (n + 1) * (3 * n + 2) := sorry
theorem oddSum_closed (n : Nat) : oddSum n = n * n := sorry
theorem three_dvd_geo (k : Nat) (hk : k % 2 = 1) : 3 ∣ geo k := sorry

end ContractSums
