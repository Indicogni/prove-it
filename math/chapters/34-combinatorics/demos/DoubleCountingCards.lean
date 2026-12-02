-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# DoubleCountingCards
More `#check` cards for lesson 34-04 and its exercises: twice a number is even, evenness as a
remainder, the size of the finite set of every vertex, and adding up inequalities term by term.
For each, which hypotheses does it need?
-/
namespace DoubleCountingCards

/-- info: @even_two_mul : ∀ {α : Type u_1} [inst : Semiring α] (a : α), Even (2 * a) -/
#guard_msgs in
#check @even_two_mul

/-- info: @Nat.even_iff : ∀ {n : ℕ}, Even n ↔ n % 2 = 0 -/
#guard_msgs in
#check @Nat.even_iff

/-- info: @Finset.card_univ : ∀ {α : Type u_1} [inst : Fintype α], Finset.univ.card = Fintype.card α -/
#guard_msgs in
#check @Finset.card_univ

/--
info: @Finset.sum_le_sum : ∀ {ι : Type u_1} {N : Type u_2} [inst : AddCommMonoid N] [inst_1 : Preorder N] {f g : ι → N}
  {s : Finset ι} [AddLeftMono N], (∀ i ∈ s, f i ≤ g i) → ∑ i ∈ s, f i ≤ ∑ i ∈ s, g i
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_le_sum

end DoubleCountingCards
