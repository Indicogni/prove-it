-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SumLemmas
The `#check` cards of lesson 34-02: peel off the last term of a sum or a product, the empty sum,
read a sum backwards, and collapse a telescoping sum. For each, say which side is simpler and in
which direction you would rewrite.
-/
namespace SumLemmas

/--
info: @Finset.sum_range_succ : ∀ {M : Type u_1} [inst : AddCommMonoid M] (f : ℕ → M) (n : ℕ),
  ∑ x ∈ Finset.range (n + 1), f x = ∑ x ∈ Finset.range n, f x + f n
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_range_succ

/--
info: @Finset.prod_range_succ : ∀ {M : Type u_1} [inst : CommMonoid M] (f : ℕ → M) (n : ℕ),
  ∏ x ∈ Finset.range (n + 1), f x = (∏ x ∈ Finset.range n, f x) * f n
-/
#guard_msgs (whitespace := lax) in
#check @Finset.prod_range_succ

/--
info: @Finset.sum_range_zero : ∀ {M : Type u_1} [inst : AddCommMonoid M] (f : ℕ → M),
  ∑ k ∈ Finset.range 0, f k = 0
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_range_zero

/--
info: @Finset.sum_range_reflect : ∀ {M : Type u_1} [inst : AddCommMonoid M] (f : ℕ → M) (n : ℕ),
  ∑ j ∈ Finset.range n, f (n - 1 - j) = ∑ j ∈ Finset.range n, f j
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_range_reflect

/--
info: @Finset.sum_range_sub : ∀ {G : Type u_1} [inst : AddCommGroup G] (f : ℕ → G) (n : ℕ),
  ∑ i ∈ Finset.range n, (f (i + 1) - f i) = f n - f 0
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_range_sub

/--
info: Finset.prod_range_add_one_eq_factorial (n : ℕ) : ∏ i ∈ Finset.range n, (i + 1) = n.factorial
-/
#guard_msgs in
#check Finset.prod_range_add_one_eq_factorial

end SumLemmas
