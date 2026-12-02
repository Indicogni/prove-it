-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# BigOperatorCards
More `#check` cards for lesson 34-02: the other way to peel a sum (off the front), the algebra
lemmas its worked proofs rewrite with, and the lemma for a sum whose range does not start at 0.
For each, say which side is simpler. Some `#check` lines write a sum and a product as plain
function applications: how does Lean print them back? Some `#eval` lines differ only by brackets
or by the operator after the body: where does the body of a `∑` stop? One proof asks `exact?` to
find a lemma, and one asks `omega` about a power of 2.
-/
namespace BigOperatorCards

/--
info: @Finset.sum_range_succ' : ∀ {M : Type u_1} [inst : AddCommMonoid M] (f : ℕ → M) (n : ℕ),
  ∑ k ∈ Finset.range (n + 1), f k = ∑ k ∈ Finset.range n, f (k + 1) + f 0
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_range_succ'

/--
info: @mul_add : ∀ {R : Type u_1} [inst : Mul R] [inst_1 : Add R] [LeftDistribClass R] (a b c : R),
  a * (b + c) = a * b + a * c
-/
#guard_msgs (whitespace := lax) in
#check @mul_add

/-- info: @pow_succ : ∀ {M : Type u_1} [inst : Monoid M] (a : M) (n : ℕ), a ^ (n + 1) = a ^ n * a -/
#guard_msgs (whitespace := lax) in
#check @pow_succ

/--
info: @Finset.sum_Ico_eq_sum_range : ∀ {M : Type u_1} [inst : AddCommMonoid M] (f : ℕ → M) (m n : ℕ),
  ∑ k ∈ Finset.Ico m n, f k = ∑ k ∈ Finset.range (n - m), f (m + k)
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_Ico_eq_sum_range

/-- info: ∑ i ∈ Finset.range 4, i : ℕ -/
#guard_msgs in
#check Finset.sum (Finset.range 4) (fun i => i)

/-- info: ∏ i ∈ Finset.range 4, (i + 1) : ℕ -/
#guard_msgs in
#check (Finset.range 4).prod (fun i => i + 1)

/-- info: fun n f => ∑ i ∈ Finset.range n, f i : ℕ → (ℕ → ℕ) → ℕ -/
#guard_msgs in
#check fun (n : ℕ) (f : ℕ → ℕ) => (Finset.range n).sum (fun i => f i)

/-- info: fun n f => (Finset.range n).sum f : ℕ → (ℕ → ℕ) → ℕ -/
#guard_msgs in
#check fun (n : ℕ) (f : ℕ → ℕ) => (Finset.range n).sum f

/-- The function form and the notation: one sum, two spellings. -/
theorem same_sum (n : ℕ) (f : ℕ → ℕ) : (Finset.range n).sum f = ∑ i ∈ Finset.range n, f i :=
  rfl

/--
info: @Finset.sum_add_distrib : ∀ {ι : Type u_1} {M : Type u_2} {s : Finset ι} [inst : AddCommMonoid M] {f g : ι → M},
  ∑ x ∈ s, (f x + g x) = ∑ x ∈ s, f x + ∑ x ∈ s, g x
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_add_distrib

/--
info: Try this:
  [apply] exact Finset.sum_add_distrib
-/
#guard_msgs in
/-- A sum of sums, split in two. Which lemma does `exact?` find? -/
theorem split_by_search (f g : ℕ → ℕ) (n : ℕ) :
    ∑ i ∈ Finset.range n, (f i + g i) = ∑ i ∈ Finset.range n, f i + ∑ i ∈ Finset.range n, g i := by
  exact?

/-- `omega` and powers of the numeral 2: is `2 ^ (k + 1)` out of its reach? -/
theorem omega_reads_powers (k s : ℕ) (h : s + 1 = 2 ^ k) : s + 2 ^ k + 1 = 2 ^ (k + 1) := by
  omega

/-- info: 8 -/
#guard_msgs in
#eval ∑ i ∈ Finset.range 3, 2 ^ i + 1

/-- info: 10 -/
#guard_msgs in
#eval ∑ i ∈ Finset.range 3, (2 ^ i + 1)

/-- info: 7 -/
#guard_msgs in
#eval ∑ i ∈ Finset.range 3, i * 2 + 1

-- The same evaluations once more, with anchors, for the lesson.
#eval ∑ i ∈ Finset.range 3, 2 ^ i + 1 -- @at unbracketed
#eval ∑ i ∈ Finset.range 3, (2 ^ i + 1) -- @at bracketed
#eval ∑ i ∈ Finset.range 3, i * 2 + 1 -- @at bodyMul

end BigOperatorCards
