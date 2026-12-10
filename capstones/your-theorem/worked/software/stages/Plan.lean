-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Plan
Stage 1 of the blueprint of `Split.lean`, as restated after `FirstPlan.lean`: every node stated
with `sorry`, and the two main theorems proved from the nodes they cite. `./prove deps` on this
file shows the plan as Lean sees it. The namespace is the file's own, `SplitPlan`, so that an
export can import this file beside `Split.lean`.

The paper proof, one claim per sentence:
1. `deal n q extra` has `n` shares (`deal_length`).
2. When `extra ≤ n`, its shares add up to `n * q + extra` (`deal_sum`).
3. Each of its shares is `q` or `q + 1` (`deal_fair`).
4. With `q = total / n` and `extra = total % n`, sentence 2 gives `n * (total / n) + total % n`,
   which is `total`; `total % n ≤ n` needs `0 < n` (`shares_sum`).
5. Sentence 3 with `q = total / n` is fairness (`shares_fair`).
-/
namespace SplitPlan

def deal : (n q extra : Nat) → List Nat
  | 0, _, _ => []
  | n + 1, q, extra => (if 0 < extra then q + 1 else q) :: deal n q (extra - 1)

def shares (total n : Nat) : List Nat := deal n (total / n) (total % n)

theorem deal_length (n q extra : Nat) : (deal n q extra).length = n := sorry

theorem deal_sum (n q extra : Nat) (h : extra ≤ n) :
    (deal n q extra).sum = n * q + extra := sorry

theorem deal_fair (n q extra : Nat) : ∀ s ∈ deal n q extra, s = q ∨ s = q + 1 := sorry

theorem shares_sum (total n : Nat) (hn : 0 < n) : (shares total n).sum = total := by
  have h := deal_sum n (total / n) (total % n) (Nat.le_of_lt (Nat.mod_lt total hn))
  rw [shares, h]
  exact Nat.div_add_mod total n

theorem shares_fair (total n : Nat) : ∃ q, ∀ s ∈ shares total n, s = q ∨ s = q + 1 :=
  ⟨total / n, deal_fair n (total / n) (total % n)⟩

end SplitPlan
