-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# CountingLemmas
The `#check` cards of lesson 34-04: swap the order of a double sum, a size as a sum of ones, a
filtered count as a sum of ones and zeros, the facts the worked double count rewrites with, the
sum of a constant, a sum taken mod `n`, oddness as a remainder, the general double-counting lemma and the handshake lemma.
Several say that two ways of counting give the same number. For each, what is being counted?
-/
namespace CountingLemmas

/--
info: @Finset.sum_comm : ∀ {α : Type u_1} {β : Type u_2} {γ : Type u_3} [inst : AddCommMonoid β] {s : Finset γ}
  {t : Finset α} {f : γ → α → β}, ∑ x ∈ s, ∑ y ∈ t, f x y = ∑ y ∈ t, ∑ x ∈ s, f x y
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_comm

/-- info: @Finset.card_eq_sum_ones : ∀ {ι : Type u_1} (s : Finset ι), s.card = ∑ x ∈ s, 1 -/
#guard_msgs in
#check @Finset.card_eq_sum_ones

/--
info: @Finset.card_filter : ∀ {ι : Type u_1} (p : ι → Prop) [inst : DecidablePred p] (s : Finset ι),
  {i ∈ s | p i}.card = ∑ i ∈ s, if p i then 1 else 0
-/
#guard_msgs (whitespace := lax) in
#check @Finset.card_filter

/--
info: @Finset.sum_congr : ∀ {ι : Type u_1} {M : Type u_2} {s₁ s₂ : Finset ι} [inst : AddCommMonoid M] {f g : ι → M},
  s₁ = s₂ → (∀ x ∈ s₂, f x = g x) → s₁.sum f = s₂.sum g
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_congr

/-- info: @Finset.mem_powerset : ∀ {α : Type u_1} {s t : Finset α}, s ∈ t.powerset ↔ s ⊆ t -/
#guard_msgs in
#check @Finset.mem_powerset

/--
info: @Finset.sum_ite_mem : ∀ {ι : Type u_1} {M : Type u_2} [inst : AddCommMonoid M] [inst_1 : DecidableEq ι] (s t : Finset ι)
  (f : ι → M), (∑ i ∈ s, if i ∈ t then f i else 0) = ∑ i ∈ s ∩ t, f i
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_ite_mem

/-- info: @Finset.inter_eq_right : ∀ {α : Type u_1} [inst : DecidableEq α] {s t : Finset α}, t ∩ s = s ↔ s ⊆ t -/
#guard_msgs in
#check @Finset.inter_eq_right

/--
info: @Finset.sum_nat_mod : ∀ {ι : Type u_1} (s : Finset ι) (n : ℕ) (f : ι → ℕ), (∑ i ∈ s, f i) % n = (∑ i ∈ s, f i % n) % n
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_nat_mod

/-- info: @Nat.odd_iff : ∀ {n : ℕ}, Odd n ↔ n % 2 = 1 -/
#guard_msgs in
#check @Nat.odd_iff

/-- info: @Nat.not_odd_iff_even : ∀ {n : ℕ}, ¬Odd n ↔ Even n -/
#guard_msgs in
#check @Nat.not_odd_iff_even

/--
info: @Finset.sum_card_bipartiteAbove_eq_sum_card_bipartiteBelow : ∀ {α : Type u_1} {β : Type u_2} (r : α → β → Prop)
  {s : Finset α} {t : Finset β} [inst : (a : α) → (b : β) → Decidable (r a b)],
  ∑ a ∈ s, (Finset.bipartiteAbove r t a).card = ∑ b ∈ t, (Finset.bipartiteBelow r s b).card
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_card_bipartiteAbove_eq_sum_card_bipartiteBelow

/-- info: @Classical.decRel : {α : Sort u_1} → (p : α → α → Prop) → DecidableRel p -/
#guard_msgs in
#check @Classical.decRel

/--
info: @Finset.sum_const : ∀ {ι : Type u_1} {M : Type u_2} {s : Finset ι} [inst : AddCommMonoid M] (b : M),
  ∑ _x ∈ s, b = s.card • b
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_const

/-- info: @smul_eq_mul : ∀ {α : Type u_1} [inst : Mul α] (a b : α), a • b = a * b -/
#guard_msgs in
#check @smul_eq_mul

/--
info: @SimpleGraph.sum_degrees_eq_twice_card_edges : ∀ {V : Type u_1} (G : SimpleGraph V) [inst : Fintype V]
  [inst_1 : DecidableRel G.Adj], ∑ v, G.degree v = 2 * G.edgeFinset.card
-/
#guard_msgs (whitespace := lax) in
#check @SimpleGraph.sum_degrees_eq_twice_card_edges

end CountingLemmas
