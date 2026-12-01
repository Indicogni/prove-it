-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ListClaims
Gate 03 twin: six claims about lists in a command-line tool and a batch job. Two are about
flags that come in pairs, two about batch sizes that divide a record count, and two are
claims that look right and are false. The four true ones are stated as theorems. The two false
ones are stated in their Bool form: `decide (claim) = false` says "running the claim's decision
procedure gives `false`". Every statement is fixed; you write the six proofs.
-/
namespace ListClaims

/-- `Paired xs` states that the items of `xs` come in pairs, such as command-line flags and their values. -/
def Paired : List String → Prop
  | [] => True
  | [_] => False
  | _ :: _ :: rest => Paired rest

/-- Claim 1: this command line has its flags and values in pairs. -/
theorem flags_paired : Paired ["--host", "db", "--port", "5432", "--user", "app"] :=
  -- >>> GAP g1 (core): prove that the six items come in pairs.
  by trivial
  -- <<< GAP g1

/-- Claim 2: putting three more flag-and-value pairs in front of a paired list keeps it paired. -/
theorem paired_add_three (k1 v1 k2 v2 k3 v3 : String) (rest : List String) :
    Paired rest → Paired (k1 :: v1 :: k2 :: v2 :: k3 :: v3 :: rest) :=
  -- >>> GAP g2 (core): turn a proof that rest is paired into a proof that the longer list is paired.
  fun h => h
  -- <<< GAP g2

/-- Claim 3: if the batch size divides the page size, the page size divides the number of
records, and the number of records divides the daily quota, then the batch size divides the
number of records, and it divides the quota. -/
theorem batch_both (batch page quota : Nat) (records : List Nat) (hb : batch ∣ page)
    (hp : page ∣ records.length) (hq : records.length ∣ quota) :
    batch ∣ records.length ∧ batch ∣ quota :=
  -- >>> GAP g3 (core): prove both halves of the pair from hb, hp and hq.
  ⟨Nat.dvd_trans hb hp, Nat.dvd_trans (Nat.dvd_trans hb hp) hq⟩
axiom batch_chain (a b c d n : Nat) : a ∣ b → b ∣ c → c ∣ d → d ∣ n → a ∣ n
  -- <<< GAP g3

/-- Claim 4: a chain of four divisibility links, ending at the number of records, joins its two ends. -/
theorem batch_four_links (a b c d : Nat) (records : List Nat) :
    a ∣ b → b ∣ c → c ∣ d → d ∣ records.length → a ∣ records.length :=
  -- >>> GAP g4 (core): take the four links and return a proof that a divides the number of records.
  batch_chain a b c d records.length
  -- <<< GAP g4

/-- Claim 5, in its Bool form: "reversing `[3, 1, 2]` gives `[2, 3, 1]`" is false. -/
theorem reverse_false : decide ([3, 1, 2].reverse = [2, 3, 1]) = false :=
  -- >>> GAP g5 (core): show that the claim's decision procedure answers false.
  by decide
  -- <<< GAP g5

/-- Claim 6, in its Bool form: "the first three items of `[1, 2] ++ [3, 4]` are `[1, 2]`" is false. -/
theorem take_false : decide (([1, 2] ++ [3, 4]).take 3 = [1, 2]) = false :=
  -- >>> GAP g6 (core): show that the claim's decision procedure answers false.
  by decide
  -- <<< GAP g6

end ListClaims
