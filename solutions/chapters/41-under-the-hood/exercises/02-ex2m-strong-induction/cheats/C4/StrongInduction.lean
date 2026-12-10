-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StrongInduction
Core 41-02-ex2m (math). Chapter 08 used strong induction: to prove `P n`, you may assume `P m`
for every `m < n`. Here you prove that principle as a theorem, from the recursor `Nat.rec` alone,
with no library principle of strong induction. Nothing here is about a particular `P`.
-/
namespace StrongInduction

/-- "`P` holds below `n`", for every `n`: every `m < n` has `P m`. Strong induction's step `h`
is all it needs. -/
theorem holds_below (P : Nat → Prop) (h : ∀ n, (∀ m, m < n → P m) → P n) :
    ∀ n, ∀ m, m < n → P m := by
  -- >>> GAP g1 (core): `P` holds below every `n`.
  intro n
  exact Nat.rec (motive := fun n => ∀ m, m < n → P m)
    (fun m hm => by cases hm)
    (fun k ih m hm => by
      by_cases hmk : m < k
      · exact ih m hmk
      · have hmeq : m = k := by omega
        rw [hmeq]
        exact h k ih)
    n
  -- <<< GAP g1

/-- Strong induction on `Nat`: if `P n` follows whenever `P` holds below `n`, then `P` holds
everywhere. -/
theorem strong (P : Nat → Prop) (h : ∀ n, (∀ m, m < n → P m) → P n) : ∀ n, P n := by
  -- >>> GAP g2 (core): `P` holds at every `n`.
  intro n
  exact (fun _ => h n (fun m _ => strong P h m)) (holds_below P h)
  -- <<< GAP g2

/-- Witness: `holds_below` applied to a property whose step can be proved. -/
theorem holds_below_witness : ∀ n, ∀ m, m < n → 0 < m + 1 :=
  holds_below (fun m => 0 < m + 1) (fun n _ => by omega)

/-- Witness: `strong` applied to a property whose step can be proved. -/
theorem strong_witness : ∀ n, 0 < n + 1 :=
  strong (fun n => 0 < n + 1) (fun n _ => by omega)

end StrongInduction
