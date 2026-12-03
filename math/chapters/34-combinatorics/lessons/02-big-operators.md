---
id: 34-02
title: Big operators
minutes: 43
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: ["∑ x ∈ s, f x", "∏ x ∈ s, f x", Finset.sum, Finset.prod, Finset.sum_range_succ, Finset.prod_range_succ, Finset.sum_range_zero, Finset.sum_range_reflect, Finset.sum_range_sub, Finset.prod_range_add_one_eq_factorial, Nat.factorial]
requires: []
lens: both
lab: proof-theater
lab_model: 34-combinatorics/examples/GaussSum
figures: [I106, I3403, I3401]
recall: [08-01-a, 34-01-b, 07-05-a]
skills: [search, adversarial-inputs, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `ih` says in an induction step, and what the goal says ({{lesson 08-01}}); which numbers `Finset.range 5` holds ({{lesson 34-01}}); and what `omega` does with a product of two unknowns ({{lesson 07-05}}). The first one matters most today. This lesson proves facts about sums by induction, and the whole trick is to make the goal mention the sum that `ih` is about.

## COMMIT

School mathematics writes a sum of many terms with a capital sigma, Σ. Mathlib writes it `∑ i ∈ s, f i`, read "the sum over `i` in `s` of `f i`". You type `∑` as `\sum` and `∈` as `\in`. Here `s` is a finite set, a `Finset` ({{lesson 34-01}}), and `f i` is the term added for each element `i` of `s`.

```commit
id: a
kind: number
prompt: `∑ i ∈ Finset.range 4, i` adds `i` for every `i` in `Finset.range 4` ({{lesson 34-01}}). What does `#eval` print for it?
answer: {{fact 34-combinatorics/demos/RangeStopsBefore#sum4 eval}}
band: exact | Right: `Finset.range 4` is the set of 0, 1, 2 and 3, so the sum is 0 + 1 + 2 + 3.
band: =0 | That is the product of 0, 1, 2 and 3, which is 0 because one factor is 0. `∑` adds the terms; multiplying them is `∏`, which comes later in this lesson. | misc=big-operator-confusion
band: =4 | That is the number of terms, not their total: the sum adds the values 0, 1, 2 and 3 themselves. | misc=sum-counts-terms
band: =10 | That is 1 + 2 + 3 + 4: `Finset.range 4` starts at 0 and stops before 4, so 4 is not a term. | misc=range-from-one
band: low | Too small. The sum keeps every term: list the members of `Finset.range 4` and check which of them you left out. | misc=sum-counts-terms
band: high | Too large. If you got 24, you multiplied 1, 2, 3 and 4: `∑` adds, and `Finset.range 4` starts at 0. | misc=big-operator-confusion
band: other | Not quite. List the members of `Finset.range 4`, which start at 0 and stop before 4, and add them. | misc=range-from-one
```

The next prompt is about an induction proof of chapter 08's Gauss sum, written with `∑`.

```commit
id: b
kind: choice
prompt: In the step case of an induction about a sum, `ih` mentions `∑ i ∈ Finset.range (k + 1), i` and the goal mentions `∑ i ∈ Finset.range (k + 1 + 1), i`. Is using `ih` here circular?
choice: x | Yes: `ih` is the statement being proved. | misc=M38
choice: y | No, and `rw [ih]` works at once, because the two sums are equal. | misc=ih-matches-goal
choice: z | No: `ih` is the claim for `k`, the goal the claim for `k + 1`. | correct
choice: w | No: split the first term, 0, off the goal's sum, and `ih`'s sum is what is left. | misc=peel-first-term
feedback: x | `ih` is the statement for one particular number, `k`, and the goal is the statement for `k + 1`. Using the claim for a smaller number is what a recursive function does when it calls itself on a smaller input. The lesson shows the step where `ih` is used.
feedback: z | Right. The goal's sum runs over one more number than `ih`'s, the last one. Split that term off first. In the lab's proof `ih` is about `2 * ∑ …`, so the 2 must then be distributed over the split (`mul_add`); only then does `ih`'s left side stand alone in the goal, and `rw [ih]` can replace it.
feedback: y | Not circular, but not equal either: the goal's sum stops after `k + 1`, `ih`'s after `k`. `rw` needs the exact text of `ih`'s left side in the goal. Splitting off the last term is the first move, and it may not be the last: in the lab, `ih`'s left side is `2 * ∑ …`, and the 2 must be distributed over the split (`mul_add`) before that text appears.
feedback: w | Splitting off the first term leaves `∑ i ∈ Finset.range (k + 1), (i + 1)`: every term moved up by one, a sum `ih` does not mention. The term to split off is the last one.
```

## LAB

:::lab proof-theater model=34-combinatorics/examples/GaussSum caption="What you're looking at: chapter 08's Gauss sum stated with ∑ and proved by induction, one tactic per line, with the goal Lean prints after each step. Step with Next and Previous, or the arrow keys."
Step to the line `rw [Finset.sum_range_succ]` in the step case. Before you press Next, find `ih`'s left side, `2 * ∑ i ∈ Finset.range (k + 1), i`, in the goal. Is it there? Press Next and look again: is it there now, exactly as `ih` writes it? Then watch what `rw [mul_add]`, `rw [ih]` and `ring` do.
:::

:::reveal a
{{fact 34-combinatorics/demos/RangeStopsBefore#sum4 eval}}. `Finset.range 4` holds 0, 1, 2 and 3, four numbers that start at 0 and stop before 4, and the sum adds them: 0 + 1 + 2 + 3. REASON shows the `#eval` lines this answer comes from.
:::

:::reveal b
Not circular. `ih` is about the sum that stops after `k`; the goal's sum stops after `k + 1`. In the lab, `rw [Finset.sum_range_succ]` splits the goal's last term off, and after it the goal is {{goals 34-combinatorics/examples/GaussSum@g3}}. `ih`'s sum is now inside the goal (Lean names the bound variable `x` instead of `i`; the name does not matter). But `ih`'s left side is `2 * ∑ …`, and here the 2 multiplies a bracket that also holds the new term. `rw [mul_add]` distributes the 2, and only then does `2 * ∑ …` stand on its own: {{goals 34-combinatorics/examples/GaussSum@g4}}. So `rw [ih]` works two lines after the split, and it fails before the split: the read-the-state item of this lesson shows that failure.
:::

:::misconception M38 src=math/chapters/34-combinatorics/examples/GaussSum.lean
Induction does not assume what it proves. `ih` is the claim for `k`, the goal is the claim for `k + 1`, and the step is a recipe that turns the first into the second, the way a recursive function computes its value at `k + 1` from its value at `k`. With sums, that recipe starts by splitting the last term off the goal's sum, so that the claim for `k` has something to talk about. After the split, a regrouping step may still be needed (here `mul_add`, which distributes the 2) before `ih`'s left side appears exactly as `ih` writes it.
:::

## REASON

### Reading a big operator

:::familiar math
You know Σ from school: Σ_{i=0}^{3} i means 0 + 1 + 2 + 3. Mathlib's version names the set the index runs over instead of its two ends: `∑ i ∈ Finset.range 4, i`.
:::

The letter `i` is a local name, bound by the `∑` the way `fun i => …` binds it, so `∑ j ∈ Finset.range 4, j` is the same sum. The same pattern with a capital pi, `∏ i ∈ s, f i` (typed `\prod`), is "the product over `i` in `s` of `f i`".

Underneath, the notation is a function applied to two arguments: `Finset.sum s (fun i => f i)`, the set and the term as a function. Lean prints the function form back as the notation:

```lean src=math/chapters/34-combinatorics/demos/BigOperatorCards.lean
/-- info: ∑ i ∈ Finset.range 4, i : ℕ -/
#guard_msgs in
#check Finset.sum (Finset.range 4) (fun i => i)
```

So one sum has two spellings: the notation, and the function form `(Finset.range n).sum f`. They are the same sum, and `rfl` proves them equal, because the notation unfolds to the function form. With a `fun` inside, Lean prints the function form back as the notation; with a bare function name such as `f`, it prints what you wrote:

```lean src=math/chapters/34-combinatorics/demos/BigOperatorCards.lean
/-- info: fun n f => ∑ i ∈ Finset.range n, f i : ℕ → (ℕ → ℕ) → ℕ -/
#guard_msgs in
#check fun (n : ℕ) (f : ℕ → ℕ) => (Finset.range n).sum (fun i => f i)

/-- info: fun n f => (Finset.range n).sum f : ℕ → (ℕ → ℕ) → ℕ -/
#guard_msgs in
#check fun (n : ℕ) (f : ℕ → ℕ) => (Finset.range n).sum f

/-- The function form and the notation: one sum, two spellings. -/
theorem same_sum (n : ℕ) (f : ℕ → ℕ) : (Finset.range n).sum f = ∑ i ∈ Finset.range n, f i :=
  rfl
```

In text you write for the checker (a definition, a helper statement, a `have` in an exercise), this chapter uses the function form for now; the course's checker does not accept the notation there yet. Statements the files give you, and every goal Lean prints, use the notation.

Mathlib calls `∑` and `∏` *big operators*: each folds an ordinary operator, `+` or `*`, over a whole finite set. Since a `Finset` is data ({{lesson 34-01}}), a sum over one is a number you can evaluate:

```lean src=math/chapters/34-combinatorics/demos/RangeStopsBefore.lean
/-- info: 6 -/
#guard_msgs in
#eval ∑ i ∈ Finset.range 4, i

/-- info: 10 -/
#guard_msgs in
#eval ∑ i ∈ Finset.range 5, i

/-- info: 24 -/
#guard_msgs in
#eval ∏ i ∈ Finset.range 4, (i + 1)
```

The product multiplies 1, 2, 3 and 4. Every sum over `Finset.range n` adds `f 0` up to `f (n − 1)`, never `f n`, because `Finset.range n` starts at 0 and stops one short of `n` ({{lesson 34-01}}):

:::figure I3401 caption="What you're looking at: the members of Finset.range n as filled dots from 0 to n − 1; a sum over Finset.range n adds f at each filled dot, so its last term is f (n − 1), never f n." misread="`Finset.range n` runs from 1 to n"

Where does the body of a `∑` end? It takes in `*` and `^`, and stops before `+` and `-`. So `∑ i ∈ Finset.range 3, i * 2 + 1` doubles every term and adds 1 once ({{fact 34-combinatorics/demos/BigOperatorCards#bodyMul eval}}), and `∑ i ∈ Finset.range 3, 2 ^ i + 1` is the sum of the powers, plus 1 once ({{fact 34-combinatorics/demos/BigOperatorCards#unbracketed eval}}), while `∑ i ∈ Finset.range 3, (2 ^ i + 1)` adds 1 to every term ({{fact 34-combinatorics/demos/BigOperatorCards#bracketed eval}}). Brackets decide which one you mean.

### The empty sum and the empty product

`Finset.range 0` has no elements. What should a sum over nothing be?

```lean src=math/chapters/34-combinatorics/demos/RangeStopsBefore.lean
/-- info: 0 -/
#guard_msgs in
#eval ∑ i ∈ Finset.range 0, i

/-- info: 1 -/
#guard_msgs in
#eval ∏ i ∈ Finset.range 0, (i + 1)
```

:::fold Write something before opening: why is the empty product 1 and not 0?
Think of a running total. A sum starts at 0 and adds each term; with no terms it stays at 0. A product starts at 1 and multiplies by each term; with no terms it stays at 1. If the empty product were 0, every product would be 0, because each one is the empty product times its terms. Each start is the value that leaves the other side alone: 0 for `+`, 1 for `*`.
:::

These values are not a convention picked for neatness. They are the only ones that keep the next fact true at `n = 0`.

### Peeling off the last term

One lemma does most of the work with sums over {{name Finset.range}}. Here is its card, and the card of its twin for products:

```lean src=math/chapters/34-combinatorics/demos/SumLemmas.lean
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
```

Read the last line of the first card: the sum over `Finset.range (n + 1)` is the sum over `Finset.range n`, plus the last term `f n`. (`M` is any type with an addition that is associative and commutative and has a 0, such as `ℕ`, `ℤ` or `ℝ`. Mathlib calls such a type an `AddCommMonoid`, an additively written commutative monoid. It is a *type class* ({{lesson 30-04}}): a bundle of operations and laws, here `+` and `0`, that Lean finds for the type by itself. Its 0 is the value of the empty sum.) At `n = 0` it says that the sum over `Finset.range 1` is the empty sum plus `f 0`, and that is right only because the empty sum is 0. The product card needs the empty product to be 1 in the same way.

:::figure I3403 caption="What you're looking at: the bars f 0 to f n of a sum over range (n + 1), regrouped by Finset.sum_range_succ into the sum over range n, which ih is about, plus the last term f n on its own." misread="the induction hypothesis already contains the new term"

This is why the lemma is the engine of induction on sums. In the step case, `ih` is about a sum over `Finset.range (k + 1)` and the goal about a sum over `Finset.range (k + 1 + 1)`. Peeling the last term off the goal's sum exposes `ih`'s sum exactly, with one new term beside it. It is recursion, as in {{lesson 08-01}}: the sum up to `k + 1` is the sum up to `k`, plus one more number.

Mathlib also has `Finset.sum_range_succ'`, which splits off the first term, `f 0`, instead:

```lean src=math/chapters/34-combinatorics/demos/BigOperatorCards.lean
/--
info: @Finset.sum_range_succ' : ∀ {M : Type u_1} [inst : AddCommMonoid M] (f : ℕ → M) (n : ℕ),
  ∑ k ∈ Finset.range (n + 1), f k = ∑ k ∈ Finset.range n, f (k + 1) + f 0
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_range_succ'
```

What is left is `∑ k ∈ Finset.range n, f (k + 1)`: every term moved by one, a sum that an `ih` about `∑ k ∈ Finset.range n, f k` never mentions. So it is the wrong tool for this lesson's steps. It is the right tool when the first term is the special one and the rest, read from 1 on, is what you know about: a row of Pascal's triangle starts with an edge entry that has a lemma of its own, and the entries after it are where Pascal's rule applies ({{lesson 34-05}}).

### Two proofs by peeling

:::two-handed math name="the Gauss sum"
Chapter 08's claim, twice the sum `0 + 1 + … + n` is `n * (n + 1)`, now with Mathlib's `∑`:

```lean src=math/chapters/34-combinatorics/examples/GaussSum.lean
theorem two_mul_sum_range (n : ℕ) : 2 * ∑ i ∈ Finset.range (n + 1), i = n * (n + 1) := by
  induction n with -- @at g1
  | zero => rfl -- @at g2
  | succ k ih =>
    rw [Finset.sum_range_succ] -- @at g3
    rw [mul_add] -- @at g4
    rw [ih] -- @at g5
    ring -- @at g6
```

The zero case is a computation: both sides are 0. In the step, {{name Finset.sum_range_succ}} peels off the last term, `k + 1`; `mul_add` multiplies the 2 into the bracket, so that `2 * ∑ …`, the left side of `ih`, stands on its own; `rw [ih]` replaces it. The card of `mul_add`:

```lean src=math/chapters/34-combinatorics/demos/BigOperatorCards.lean
/--
info: @mul_add : ∀ {R : Type u_1} [inst : Mul R] [inst_1 : Add R] [LeftDistribClass R] (a b c : R),
  a * (b + c) = a * b + a * c
-/
#guard_msgs (whitespace := lax) in
#check @mul_add
```

What is left is a polynomial identity in `k`, and `ring` ({{lesson 31-03}}) checks it in one step. In {{lesson 08-02}}, core Lean had no `ring`, and the same identity took a `calc` chain of named rewrites.
:::

:::two-handed code name="the running total"
A loop that adds `f 0`, `f 1`, … into an accumulator, written as recursion, and the proof that after `n` rounds it holds Mathlib's sum:

```lean src=math/chapters/34-combinatorics/examples/RunningTotal.lean
def total (f : ℕ → ℕ) : ℕ → ℕ
  | 0 => 0
  | n + 1 => total f n + f n

/-- After `n` rounds, the loop's total is the sum of `f` over `Finset.range n`. -/
theorem total_eq_sum (f : ℕ → ℕ) (n : ℕ) : total f n = ∑ i ∈ Finset.range n, f i := by
  induction n with -- @at t1
  | zero => rfl -- @at t2
  | succ k ih =>
    rw [total] -- @at t3
    rw [ih] -- @at t4
    rw [Finset.sum_range_succ] -- @at t5
```

The loop invariant is "after `k` rounds, the accumulator is the sum over `Finset.range k`". The two lines of `total` and `Finset.sum_range_succ` say the same thing: round `k + 1` adds `f k` to what round `k` left. After `rw [total]` and `rw [ih]`, the left side is already `∑ i ∈ Finset.range k, f i + f k`, and peeling the right side makes the two sides the same term, so `rw` closes the goal by itself.
:::

### Finding a lemma with `exact?`

Each lemma name on this page had to be found once. `exact?` searches the library for a lemma that closes the goal as it stands and prints the line it found under "Try this", which you then paste in its place. A sum of terms `f i + g i`, split into two sums, in `demos/BigOperatorCards.lean`:

```lean src=math/chapters/34-combinatorics/demos/BigOperatorCards.lean
/--
info: Try this:
  [apply] exact Finset.sum_add_distrib
-/
#guard_msgs in
/-- A sum of sums, split in two. Which lemma does `exact?` find? -/
theorem split_by_search (f g : ℕ → ℕ) (n : ℕ) :
    ∑ i ∈ Finset.range n, (f i + g i) = ∑ i ∈ Finset.range n, f i + ∑ i ∈ Finset.range n, g i := by
  exact?
```

The tag `[apply]` is a label, not Lean code: paste only the part after it, `exact Finset.sum_add_distrib`, in place of `exact?` (in the editor, clicking the suggestion does the same). Its card, in the same file:

```lean src=math/chapters/34-combinatorics/demos/BigOperatorCards.lean
/--
info: @Finset.sum_add_distrib : ∀ {ι : Type u_1} {M : Type u_2} {s : Finset ι} [inst : AddCommMonoid M] {f g : ι → M},
  ∑ x ∈ s, (f x + g x) = ∑ x ∈ s, f x + ∑ x ∈ s, g x
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_add_distrib
```

The search works on the goal you have reached, so reach the right goal first. Where an exercise turns `exact?` off, the lemma is the point of the exercise.

### When omega meets a product

Why `ring` and not `omega`? `demos/GaussOmega.lean` makes the same rewrites and then calls `omega`:

:::read-the-error 34-combinatorics/demos/GaussOmega
- Lean underlines `omega`, on line {{fact 34-combinatorics/demos/GaussOmega first_error_line}}: the rewrites went through, and `omega` could not finish.
- "a possible counterexample may satisfy the constraints" means `omega` found no contradiction in the negated goal, so as far as it can tell the goal might be false. It lists the facts it used, in letters.
- The `where` block says what the letters are. `a` is the sum: `omega` also read `ih`, which ties `k * (k + 1)` to `2 * a`, and used it to remove that product. `b` is the product `(k + 1) * (k + 1 + 1)`, and `c` is `k`. The `↑` on each of them is not {{lesson 34-01}}'s arrow from a `Finset` to a `Set`: `omega` moves every natural number into ℤ before it reasons, and `↑` marks that cast ({{lesson 31-02}}).
- The last constraint, `2*a - b + 2*c ≤ -3`, is the negated goal: with `ih` used, the goal's left side is `2 * a + 2 * (c + 1)`, and the constraint says that this is less than `b`, one of the two ways the goal's equation can fail. The lines above it only say that each letter is at least 0, so nothing rules it out.
- `omega` handles sums of unknowns and unknowns times fixed numbers; a product of two unknowns is a single opaque *atom* to it ({{lesson 07-05}}). It cannot multiply `b` out, so it cannot see that `b` equals `k * (k + 1) + 2 * (k + 1)`. The real cause is that the goal is nonlinear, not that the claim is false. The fix is `ring`, which multiplies out both sides and compares them.
:::

Not every term that looks nonlinear stops `omega`. It knows that a power of a numeral base, such as `2 ^ (k + 1)`, is twice `2 ^ k`; `omega_reads_powers` in `demos/BigOperatorCards.lean` closes `s + 2 ^ k + 1 = 2 ^ (k + 1)` from `s + 1 = 2 ^ k` with `omega` alone, and the Warm-up needs exactly that.

### Reading a sum backwards

Some arguments about sums use no induction. The oldest is the story of the young Gauss: write the sum forwards and backwards, and add the two rows column by column.

```lean src=math/chapters/34-combinatorics/demos/SumLemmas.lean
/--
info: @Finset.sum_range_reflect : ∀ {M : Type u_1} [inst : AddCommMonoid M] (f : ℕ → M) (n : ℕ),
  ∑ j ∈ Finset.range n, f (n - 1 - j) = ∑ j ∈ Finset.range n, f j
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_range_reflect
```

Taking the terms in the order `n − 1 − j` instead of `j` lists the same terms backwards, so the total does not change.

:::figure I106 caption="What you're looking at: (a) a sum and its reverse, whose columns all equal n − 1; (b) differences of neighbours, where each inner term cancels and f n − f 0 is left." misread="reindexing changes the sum"

:::deeper
Panel (a) as a Lean proof, `examples/GaussPairing.lean`. It adds the sum to its reverse with `Finset.sum_add_distrib`, shows every column is `n - 1` with `Finset.sum_congr`, and counts the columns with `Finset.sum_const`:

```lean src=math/chapters/34-combinatorics/examples/GaussPairing.lean
theorem two_mul_sum_range_pairing (n : ℕ) : 2 * ∑ i ∈ Finset.range n, i = n * (n - 1) := by
  have h := Finset.sum_range_reflect (fun i => i) n
  rw [two_mul]
  nth_rw 2 [← h]
  rw [← Finset.sum_add_distrib]
  rw [Finset.sum_congr rfl (g := fun _ => n - 1)]
  · rw [Finset.sum_const, Finset.card_range, smul_eq_mul]
  · intro i hi
    rw [Finset.mem_range] at hi
    omega
```

`nth_rw 2 [← h]` ({{lesson 31-05}}) rewrites only the second copy of the sum into its reversed form. In the last line, `Finset.sum_const` turns a sum of `n` copies of the constant into `n • (n - 1)`, where `•` is "added that many times" ({{lesson 34-04}} reads it), and `smul_eq_mul` makes that a product. The last goal asks, for each `i` below `n`, that `i + (n - 1 - i) = n - 1`; with `i < n` in hand, that is linear, so `omega` closes it. This sums over `Finset.range n`, not `Finset.range (n + 1)`, so it is a different statement from `two_mul_sum_range`: compare them at `n = 0`.
:::

### Sums that collapse

A sum of differences of neighbours *telescopes*: in `(f 1 - f 0) + (f 2 - f 1) + …`, each `f k` is added once and taken away once, except the last and the first, as panel (b) shows.

```lean src=math/chapters/34-combinatorics/demos/SumLemmas.lean
/--
info: @Finset.sum_range_sub : ∀ {G : Type u_1} [inst : AddCommGroup G] (f : ℕ → G) (n : ℕ),
  ∑ i ∈ Finset.range n, (f (i + 1) - f i) = f n - f 0
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_range_sub
```

The lemma now asks `G` to be an abelian group, `AddCommGroup`: it needs subtraction that undoes addition. In `ℕ` it does not, because `ℕ` subtraction stops at 0 ({{lesson 12-03}}), so `examples/TelescopePowers.lean` works in `ℤ`:

```lean src=math/chapters/34-combinatorics/examples/TelescopePowers.lean
theorem telescope_pow (n : ℕ) :
    ∑ i ∈ Finset.range n, ((2 : ℤ) ^ (i + 1) - 2 ^ i) = 2 ^ n - 1 := by
  have h := Finset.sum_range_sub (fun i => (2 : ℤ) ^ i) n -- @at p1
  rw [h, pow_zero] -- @at p2
```

The `have` line puts the lemma, used at the function `fun i => 2 ^ i`, into the context:

:::state 34-combinatorics/examples/TelescopePowers@p1 after

`h` already matches the goal's left side, and `pow_zero` turns the leftover `2 ^ 0` into 1.

One product has a name of its own: the product of `i + 1` over `Finset.range n` is `n` factorial, `1 * 2 * … * n`. Mathlib writes it `n.factorial`:

```lean src=math/chapters/34-combinatorics/demos/SumLemmas.lean
/--
info: Finset.prod_range_add_one_eq_factorial (n : ℕ) : ∏ i ∈ Finset.range n, (i + 1) = n.factorial
-/
#guard_msgs in
#check Finset.prod_range_add_one_eq_factorial
```

<!-- lint-allow: number reason=the 0, 1 and 2 of the paper proof are terms of the formula, not counts -->
:::paper
Claim: for every natural number n, 2(0 + 1 + ⋯ + n) = n(n + 1). Proof by induction on n. Base case: for n = 0 both sides are 0. Step: assume 2(0 + 1 + ⋯ + k) = k(k + 1). Split the last term off the sum up to k + 1: 2(0 + 1 + ⋯ + (k + 1)) = 2(0 + 1 + ⋯ + k) + 2(k + 1). By the assumption this is k(k + 1) + 2(k + 1) = (k + 1)(k + 2), which is the claim for k + 1.
:::

:::not-proved
`two_mul_sum_range` states twice the sum. It says nothing about the halved form `n * (n + 1) / 2` in `ℕ`, where `/` rounds down ({{lesson 12-03}}); the division happens to be exact here, but that needs its own proof. It covers sums over `Finset.range (n + 1)`, starting at 0, and natural numbers only. Its axioms: {{fact 34-combinatorics/examples/GaussSum axioms}}.
:::

:::from-code
A `Finset` has no order, so a sum over it cannot be "add the elements from left to right". That is why the cards ask for `AddCommMonoid`: Mathlib proves once that every order gives the same total when `+` is associative and commutative, and the sum is that total. A left fold over a `List`, `List.foldl`, has no such requirement and can depend on the order.
:::

:::from-math
`∑ x ∈ s, f x` is Σ_{x∈s} f(x), with the index set named explicitly. For a range that does not start at 0, Mathlib uses `Finset.Ico m n`, the numbers from `m` up to but not including `n`, and `Finset.sum_Ico_eq_sum_range` shifts such a sum back to a `Finset.range` (its card is in `demos/BigOperatorCards.lean`).
:::

## IN YOUR EDITOR

Open `math/chapters/34-combinatorics/examples/GaussSum.lean` and put the cursor at the end of the line `rw [Finset.sum_range_succ]` in the step case, line {{fact 34-combinatorics/examples/GaussSum#g3 line}}. The Infoview shows:

:::state 34-combinatorics/examples/GaussSum@g3 after

Find `ih`'s sum inside the goal. Then move the cursor to the end of `rw [ih]` and check that the sum is gone. Check this lesson's exercises from the repository root:

```sh
./prove check 34-02
```

To check the worked file on its own, run `./prove check math/chapters/34-combinatorics/examples/GaussSum.lean`. You should see:

:::expected 34-combinatorics/examples/GaussSum

## PRACTICE

**Warm-up** (`34-02-ex1`): the powers of 2 below `2 ^ n`, plus one, make `2 ^ n`. A blank proof: induction, peel, and a linear finish.

**Core** (`34-02-ex2`): write the statement "`g` is the running total of `f`" yourself, and prove the theorems that test it, among them what every running total does at 0.

**Stretch** (`34-02-ex3`, off the clock): the sum of the cubes is the square of the sum. The step needs a fact about the plain sum: state it as a helper yourself, or find it in Mathlib.

**Read the proof state** (`34-02-st`, off the clock): a teammate wrote `rw [ih]` first and Lean refused. Name the failing line and the lemma that must come before it, then write the step.

Every item here may need a Mathlib lemma name you have not seen yet. The `#check` cards on this page are a start; finding the rest is part of the work.

:::exercises

## EXPLAIN IT

Open `math/chapters/34-combinatorics/NOTES.md` (run `./prove notes 34` first if it does not exist yet) and answer the three prompts under 34-02, about the Core exercise.

Compare your answers with "34-02 check your explanation" in `math/chapters/34-combinatorics/HINTS.md`.

## CARDS

```card
id: 34-02-a
q: What are the empty sum and the empty product, and why exactly those values?
a: The empty sum is 0 and the empty product is 1: the values that change nothing under `+` and `*`, so that "peel off the last term" stays true at `n = 0`.
```

```card
id: 34-02-b
q: Which term does `Finset.sum_range_succ` split off, and why is it the one an induction step needs?
a: The last one, `f n`: what is left is the sum over `Finset.range n`, which is exactly the sum the induction hypothesis talks about.
```
