---
id: 34-05
title: Binomial coefficients
minutes: 40
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [fin_cases]
constructs: [Nat.choose, Nat.choose_succ_succ', Nat.choose_zero_right, Nat.choose_self, Nat.choose_one_right, Nat.choose_symm, Nat.sum_Icc_choose]
requires: []
lens: both
lab: proof-theater
lab_model: 34-combinatorics/examples/BinomialSmall
figures: [I109, I109b, I3405, I3405b]
recall: [10-02-a, 33-04-b, 34-04-a]
skills: [search, adversarial-inputs, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `decide` needs before it can close a goal ({{lesson 10-02}}), how `interval_cases` splits a bounded variable into values ({{lesson 33-04}}), and counting one set of pairs in two ways ({{lesson 34-04}}). The first matters most. Today you meet a tactic that turns one goal about a variable into several goals about numbers, and `decide` is often what closes them.

## COMMIT

This lesson counts subsets by size. `n.choose k` is read "n choose k": the number of ways to pick `k` things out of `n`. Both questions are about checking small cases by machine.

```commit
id: a
kind: choice
prompt: Which of these four goals does `decide` close on its own?
choice: y | `n.choose 1 = n`, where `n : ℕ` is a variable of the theorem | misc=decide-handles-variables
choice: z | `(Finset.range 10).powerset.card = 1024` | misc=M45
choice: w | `({1, 2} : Set ℕ) ⊆ {1, 2, 3}` | misc=M45
choice: x | `∀ n ∈ Finset.range 30, n.choose 2 * 2 = n * (n - 1)` | correct
feedback: x | Right. The `n` here is bound by `∀ n ∈ Finset.range 30`, so the statement has no free variable: it is thirty closed checks, and Lean can decide a `∀` over an explicit finite set.
feedback: y | The claim is true for every `n`, and that is the problem. `decide` evaluates one closed proposition to `true` or `false`; with `n` free there is nothing to evaluate. Lean refuses at once, and REASON reads its message.
feedback: z | This one is closed, decidable and true, and {{lesson 34-01}} showed `decide` failing on it: Lean evaluates it by unfolding definitions, and the depth of the unfolding grows with the number of subsets until it passes Lean's default recursion limit. Two size lemmas and arithmetic on numerals proved it there instead.
feedback: w | `Set ℕ` is a predicate ({{lesson 34-01}}): `{1, 2, 3}` is the rule "is 1, 2 or 3", not a list Lean can walk through. Lean finds no `Decidable` instance for this subset claim. The same claim about `Finset ℕ` is decided at once.
```

```commit
id: b
kind: number
prompt: `k` is a natural number, and `hk : k ∈ Finset.range 3` is a hypothesis. The tactic `fin_cases hk` does a proof by cases on `hk`. How many goals are open right after it?
answer: {{fact 34-combinatorics/examples/BinomialSmall#c1 goals_after}}
band: exact | Right: one goal for each element of `Finset.range 3`, with that element in place of `k`.
band: =1 | One would mean `fin_cases` checks every value and hands back a single goal. It leaves one goal per value instead, each for you to close. | misc=fin-cases-one-goal
band: =4 | Four counts 3 as an element: `Finset.range 3` stops before 3 (the number-line figure in {{lesson 34-01}}). | misc=range-from-one
band: low | Too few. `fin_cases` does not close the cases for you: each case becomes a goal of its own. | misc=fin-cases-one-goal
band: high | Too many. The split makes one goal per element of the finite set, not one per hypothesis or per later tactic. | misc=fin-cases-one-goal
band: other | Not quite. List the elements of `Finset.range 3`: the split makes one goal per element. | misc=fin-cases-one-goal
```

## LAB

The lab's theorem, `binomial_small`, expands a power of `x + 1`. On paper, (x + 1)² = 1 + 2x + x², and its coefficients are {{fact 34-combinatorics/demos/PascalRows#r2 eval}}, which REASON meets again as row 2 of Pascal's triangle. The theorem says the same for the exponents `k` in `Finset.range 3`: `(x + 1) ^ k` is the sum of `k.choose i * x ^ i` for `i` from 0 to `k`. `x` is any natural number, so `decide` has nothing to evaluate; `fin_cases hk` does the proof by cases.

:::lab proof-theater model=34-combinatorics/examples/BinomialSmall caption="What you're looking at: the expansion of (x + 1) ^ k, split by fin_cases into one goal per value of k, each goal closed on its own. Step with Next and Previous, or the arrow keys."
Step to `fin_cases hk`. Before you press Next, say how many goals it leaves and what stands in place of `k` in each: that is commit b. Then step through the first case: which sum does `simp only` unfold, and what is left for `ring`?
:::

:::reveal a
Only the statement over `Finset.range 30`. Its `n` is bound by the `∀`, so it is a closed statement: thirty checks, each a computation on numerals, and Lean has a `Decidable` instance for "for every element of an explicit finite set". Each of the other three fails for a different reason, and each reason is one condition `decide` needs: no free variable (`n.choose 1 = n`), an evaluation small enough to finish within the default limits (the powerset count), a `Decidable` instance (the `Set` version).
:::

:::misconception M45 src=math/chapters/34-combinatorics/demos/DecideLimits.lean
`decide` does not prove "any true statement about finite things". It evaluates one closed proposition through a `Decidable` instance, and the evaluation has to finish within `decide`'s default limits. Two of the failures behind commit a's other choices, as Lean prints them (`DecideLimits.lean` locks each message with `#guard_msgs`; the third, the free variable, has its own section in REASON):

```lean src=math/chapters/34-combinatorics/demos/DecideLimits.lean
/--
error: failed to synthesize
  Decidable ({1, 2} ⊆ {1, 2, 3})

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
example : ({1, 2} : Set ℕ) ⊆ {1, 2, 3} := by
  decide
```

```lean src=math/chapters/34-combinatorics/demos/DecideLimits.lean
/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : (Finset.range 10).powerset.card = 1024 := by
  decide
```

The limit is a default, not a wall: `powerset_ten_raised` in the same file passes once `maxRecDepth` is raised for that one declaration. Raising it is rarely the fix. A closed statement that is too big for `decide`'s default limits usually has a proof that does not evaluate it, and here {{lesson 34-01}}'s two size lemmas and a line of arithmetic on numerals do the job, at any size:

```lean src=math/chapters/34-combinatorics/demos/DecideLimits.lean
/-- The same count as the ten-element `decide`, by two lemmas and arithmetic on numerals. -/
theorem powerset_ten : (Finset.range 10).powerset.card = 1024 := by
  rw [Finset.card_powerset, Finset.card_range]
  norm_num
```
:::

:::reveal b
`fin_cases hk` makes one goal per element, with `k` replaced by that element and `hk` gone: {{fact 34-combinatorics/examples/BinomialSmall#c1 goals_after}} goals in all. Here the elements are 0, 1 and 2, since `Finset.range 3` stops before 3. The lab shows the goals, and REASON draws the split.
:::

## REASON

### What n choose k counts

Start from a set with `n` elements. A **k-subset** is a subset with exactly `k` elements. `n.choose k`, read "n choose k", is the number of k-subsets. A subset has no order: {0, 1} and {1, 0} are the same subset, counted once. Choosing "first one, then another" counts every subset once per order of its elements, `k!` times in all; that ordered count is not `n.choose k`.

Mathlib makes the subsets themselves a `Finset`: `Finset.powersetCard k s`, read "the k-subsets of s". Its size is what `n.choose k` counts on paper; Mathlib proves the two agree:

```lean src=math/chapters/34-combinatorics/demos/SubsetsBySize.lean
/--
info: @Finset.card_powersetCard : ∀ {α : Type u_1} (n : ℕ) (s : Finset α),
  (Finset.powersetCard n s).card = s.card.choose n
-/
#guard_msgs (whitespace := lax) in
#check @Finset.card_powersetCard
```

Read it as: the `n`-subsets of a finite set `s` number `s.card.choose n`. (The lemma's `n` is the subset size, this lesson's `k`.)

{{name Nat.choose}} itself is not defined by counting. It is defined by recursion on both numbers, and Lean prints the definition as a `match` with three rows:

```lean src=math/chapters/34-combinatorics/demos/BinomialCards.lean
/--
info: Nat.choose.eq_def (x✝ x✝¹ : ℕ) :
  x✝.choose x✝¹ =
    match x✝, x✝¹ with
    | x, 0 => 1
    | 0, n.succ => 0
    | n.succ, k.succ => n.choose k + n.choose (k + 1)
-/
#guard_msgs in
#check Nat.choose.eq_def
```

`x✝` and `x✝¹` are names Lean made up for the two arguments, and `n.succ` is `n + 1`. Read the rows as: choosing nothing can be done one way ({{name Nat.choose_zero_right}}); choosing something from nothing, no way (`Nat.choose_zero_succ`); and the third row is Pascal's rule. `Finset.card_powersetCard` is Mathlib's proof that "count the subsets" and "follow the three rows" agree.

### Pascal's rule from first principles

Take the (k + 1)-subsets of the n + 1 numbers {0, …, n}, and look at the last number, n. Each subset either contains n or leaves it out, never both. If it contains n, the other k elements come from {0, …, n − 1}: `n.choose k` ways. If it leaves n out, all k + 1 elements come from {0, …, n − 1}: `n.choose (k + 1)` ways. Add the two kinds:

```lean src=math/chapters/34-combinatorics/demos/ChooseLemmas.lean
/--
info: Nat.choose_succ_succ' (n k : ℕ) : (n + 1).choose (k + 1) = n.choose k + n.choose (k + 1)
-/
#guard_msgs in
#check Nat.choose_succ_succ'
```

This is `Nat.choose_succ_succ` written with `+ 1`, the form the proofs in this lesson use. Every induction on a row or a column of the triangle has this rule at its centre.

:::figure I109 caption="What you're looking at: Pascal's triangle as empty cells; arrows show a cell of row n + 1 as the sum of the two above it, and the panel splits one case's subsets by whether they contain the last number n." misread="the triangle is the proof"

The figure has no numbers on purpose. The values come from Lean, rows 0 to 6 computed by `Nat.choose` in `demos/PascalRows.lean`:

| Row | Entries `n.choose 0` to `n.choose n` |
|---|---|
| 0 | {{fact 34-combinatorics/demos/PascalRows#r0 eval}} |
| 1 | {{fact 34-combinatorics/demos/PascalRows#r1 eval}} |
| 2 | {{fact 34-combinatorics/demos/PascalRows#r2 eval}} |
| 3 | {{fact 34-combinatorics/demos/PascalRows#r3 eval}} |
| 4 | {{fact 34-combinatorics/demos/PascalRows#r4 eval}} |
| 5 | {{fact 34-combinatorics/demos/PascalRows#r5 eval}} |
| 6 | {{fact 34-combinatorics/demos/PascalRows#r6 eval}} |

Check Pascal's rule on any inner entry of row 6 against the two entries of row 5 that sit over it. The edges have their own lemmas, `Nat.choose_zero_right` and {{name Nat.choose_self}}, and one step past the right edge the entry is 0:

```lean src=math/chapters/34-combinatorics/demos/ChooseLemmas.lean
/-- info: Nat.choose_succ_self (n : ℕ) : n.choose n.succ = 0 -/
#guard_msgs in
#check Nat.choose_succ_self
```

The rows also read the same from both ends:

```lean src=math/chapters/34-combinatorics/demos/ChooseLemmas.lean
/-- info: @Nat.choose_symm : ∀ {n k : ℕ}, k ≤ n → n.choose (n - k) = n.choose k -/
#guard_msgs in
#check @Nat.choose_symm
```

Why the hypothesis `k ≤ n`? Try an input outside the triangle. `(3 : ℕ).choose 5` evaluates to {{fact 34-combinatorics/demos/BinomialCards#beyond eval}}: a three-element set has no five-element subsets (`Nat.choose_eq_zero_of_lt`). But `3 - 5` is 0 in ℕ, so the left side would be `(3 : ℕ).choose 0`, an edge cell. Without `k ≤ n` the lemma would be false.

:::fold Write something before opening: what does row 4 add up to, and row 6? Guess row n.
The row sums, computed in `demos/PascalRows.lean`, are {{fact 34-combinatorics/demos/PascalRows#sum4 eval}} for row 4 and {{fact 34-combinatorics/demos/PascalRows#sum6 eval}} for row 6. Read row n by size: it counts the subsets of an n-element set with 0 elements, then 1, and so on up to n. Together that is every subset, once ({{lesson 34-01}} counted them all). Mathlib states the general fact as `Nat.sum_range_choose` (card in `demos/ChooseLemmas.lean`). Gate 34 asks you to prove it from Pascal's rule, under imports where that lemma does not exist, so this lesson names it and proves nothing about it.
:::

### Two views of one column

:::figure I3405 caption="What you're looking at: the figure from 34-01, four yes/no choices that build every subset of {0, 1, 2, 3} as a four-bit mask; the masks with two bits set are the 2-subsets counted here." misread="a subset is an ordered list of its elements"

:::figure I3405b caption="What you're looking at: all sixteen masks, sorted into columns by how many bits are on; the column for k bits on holds the k-subsets, so its size is (4 : ℕ).choose k." misread="a k-subset is counted once for each order of its elements"

:::two-handed code name="the masks with two bits set"
In {{lesson 34-01}} a subset of `Finset.range 4` was a four-bit flag mask: bit `i` set means `i` is in the subset. A mask is a set of positions, not a sequence of picks, so it has no order. The 2-subsets are the masks with exactly two bits set: a filter on the popcount (the number of bits set) over all the masks. Lean lists that group and counts it:

```lean src=math/chapters/34-combinatorics/demos/SubsetsBySize.lean
#eval Finset.powersetCard 2 (Finset.range 4) -- @at twoOfFour
#eval (Finset.powersetCard 2 (Finset.range 4)).card -- @at twoOfFourCard
```

The first prints {{fact 34-combinatorics/demos/SubsetsBySize#twoOfFour eval}}, the second {{fact 34-combinatorics/demos/SubsetsBySize#twoOfFourCard eval}}, which is `(4 : ℕ).choose 2` in the table of rows above.
:::

:::two-handed math name="the pairs column"
Columns of the triangle count from 0, like {{name Finset.range}}: column `k` holds the entries `n.choose k`. Column 2 holds `(n + 1).choose 2`, the number of pairs from `n + 1` things. Pair each number `i` with every smaller number: `i` has `i` partners, so the pairs number `0 + 1 + … + n`. An induction proves it with no picture of pairs at all:

```lean src=math/chapters/34-combinatorics/examples/SecondColumn.lean
theorem sum_range_eq_choose_two (n : ℕ) :
    ∑ i ∈ Finset.range (n + 1), i = (n + 1).choose 2 := by
  induction n with -- @at p1
  | zero => rfl -- @at p2
  | succ k ih =>
    rw [Finset.sum_range_succ] -- @at p3
    rw [ih] -- @at p4
    rw [Nat.choose_succ_succ' (k + 1) 1] -- @at p5
    rw [Nat.choose_one_right] -- @at p6
    ring -- @at p7
```

<!-- lint-allow: number reason=row and column indices of the triangle, not counts -->
The first two rewrites are {{lesson 34-02}}'s move: peel off the last term, then use `ih`. The third is Pascal's rule: it splits the entry at row `k + 2`, column 2 into the entries at row `k + 1`, columns 1 and 2 (the lemma is applied with `n = k + 1` and `k = 1`).
:::

In the pairs column, Pascal's rule leaves this goal:

:::state 34-combinatorics/examples/SecondColumn@p5 after

<!-- lint-allow: number reason=row and column indices of the triangle, not counts -->
Why name the row and the column, `(k + 1) 1`? The goal has two entries with the shape `(n + 1).choose (k + 1)` of the lemma's left side, one on each side. Without the arguments, `rw` rewrites the first one it finds, the entry on the left: `second_column_step` in `demos/BinomialCards.lean` shows the goal that leaves, {{goals 34-combinatorics/demos/BinomialCards@w1}}. The lemma, used at column 1, writes the next column as `1 + 1`; Lean matched it with the goal's 2, because the two are the same number by definition, and the result keeps the form `1 + 1`. The Core makes the same choice at row `m + 1`, column `k`.

{{name Nat.choose_one_right}} then turns `(k + 1).choose 1` into `k + 1`. `ring` finishes: it treats `(k + 1).choose 2` as an unknown number, an atom, and the two sides hold the same terms in a different order. The masks with two bits set counted one entry of column 2; the pairs column proves a formula for every entry of it.

### Small cases: what decide needs

Commit a showed `decide` failing three ways. It needs three things: a **closed** statement (no free variable), a **`Decidable`** instance for it, and an evaluation **small** enough to finish. The first is the one people trip on most, and its message is short:

:::read-the-error 34-combinatorics/demos/DecideFreeVariable
- Lean underlines `decide` itself, on line {{fact 34-combinatorics/demos/DecideFreeVariable first_error_line}}: the tactic failed, not the statement.
- "Expected type must not contain free variables" names the problem: the goal, printed under it, mentions `n`, a variable of the theorem. `decide` can evaluate a statement about numerals, or about every `n` in an explicit finite set, as in commit a; it cannot evaluate a statement about an unknown `n`.
- The hint offers `+revert`, an option this course does not use. Reverting would turn the goal into "for every natural number `n`, …", a statement about infinitely many cases, which no evaluation can check.
- The fix is a proof: the library has it as `Nat.choose_one_right` (card in `demos/ChooseLemmas.lean`). Or bound `n` to a finite range, as commit a's `∀ n ∈ Finset.range 30` does, and accept that the result says nothing past 29.
:::

### fin_cases: one goal per element

Often the variable is bounded by a hypothesis, such as `hk : k ∈ Finset.range 3`, and another variable stays free, so `decide` cannot help even after you bound `k`. The tactic {{tactic fin_cases}} reads such a hypothesis: if `k` is in an explicit finite set, it makes one goal per element, with `k` replaced by that element and the hypothesis used up. The lab's whole proof:

```lean src=math/chapters/34-combinatorics/examples/BinomialSmall.lean
theorem binomial_small (x k : ℕ) (hk : k ∈ Finset.range 3) :
    (x + 1) ^ k = ∑ i ∈ Finset.range (k + 1), k.choose i * x ^ i := by
  fin_cases hk -- @at c1
  · simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.choose_self] -- @at c2
    ring -- @at c3
  · simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.choose_zero_right,
      Nat.choose_self]
    ring -- @at c5
  · simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.choose_zero_right,
      Nat.choose_one_right, Nat.choose_self]
    ring -- @at c7
```

One goal goes in, one goal per element comes out, and in each `k` is a numeral and `hk` is gone:

:::tree 34-combinatorics/examples/BinomialSmall
:::

After the split, `x` is still free in each goal, so `decide` still has nothing to evaluate. Each goal is now a fixed polynomial identity. In each, `simp only` unfolds the short sum ({{name Finset.sum_range_succ}} peels its terms off, {{name Finset.sum_range_zero}} ends it) and the edge entries of the triangle, and `ring` closes what is left. In the third case the expansion of (x + 1)² appears:

:::state 34-combinatorics/examples/BinomialSmall@c7 before

The coefficients that appear are row 0, row 1 and row 2 of the triangle.

:::familiar math
This is proof by exhaustion over a finite index set, what you write on paper as "check each value of k separately". The general statement is the binomial theorem; Mathlib has it as `add_pow` (card in `demos/BinomialCards.lean`), and a finite split could never prove it for every `k`.
:::

`fin_cases` needs the set to be explicit, written out or computable to its elements, like `Finset.range 3`. For a bound such as `hk : k < 3`, use `interval_cases k` ({{lesson 33-04}}).

:::fold Write something before opening: after interval_cases k on hk : k < 3, what is left in the context?
`interval_cases` also makes one goal per value. Compare its first goal with the first `fin_cases` goal in the `BinomialSmall` tree of this section: `k` and the bound stay in the context, with the value put into the bound, while `fin_cases` removes both.

{{goals 34-combinatorics/demos/IntervalCasesContrast@i1}}
:::

### Rows and columns

`Nat.sum_range_choose` adds a row (the row-sum fold); you prove that one at the gate. {{name Nat.sum_Icc_choose}} adds a column:

```lean src=math/chapters/34-combinatorics/demos/ChooseLemmas.lean
/--
info: Nat.sum_Icc_choose (n k : ℕ) : ∑ m ∈ Finset.Icc k n, m.choose k = (n + 1).choose (k + 1)
-/
#guard_msgs in
#check Nat.sum_Icc_choose
```

`Finset.Icc k n` is the interval {k, …, n}. Column `k` added from row `k` down to row `n` is the entry one row lower and one column to the right: the hockey stick, named after its shape on the triangle.

:::figure I109b caption="What you're looking at: Pascal's triangle as empty cells; column k from row k down to row n is the handle, and the cell one row lower and one column right is the blade, their sum." misread="the hockey stick adds a row of the triangle"

`sum_range_eq_choose_two` is the hockey stick at `k = 1`: adding column 1, whose entries `i.choose 1` are `i`, gives the entry in column 2. (Its sum starts at row 0, and row 0 of column 1 is 0, so nothing is added.) The Core exercise asks for the hockey stick over `Finset.range (n + 1)` for every `k`, by the induction of the pairs column.

:::paper
Claim: for every natural number n, 0 + 1 + … + n = (n + 1) choose 2. Induction on n. For n = 0 both sides are 0: the sum has the one term 0, and a one-element set has no two-element subsets. To pass from k to k + 1, assume 0 + 1 + … + k = (k + 1) choose 2. Then 0 + 1 + … + (k + 1) = (k + 1) choose 2 + (k + 1). By Pascal's rule, (k + 2) choose 2 = (k + 1) choose 1 + (k + 1) choose 2, and (k + 1) choose 1 = k + 1. The two sides agree.
:::

:::not-proved
`sum_range_eq_choose_two` relates two natural-number expressions. It says nothing about the formula n(n + 1)/2 for the same sum; connecting the two needs `Nat.choose_two_right` and division in ℕ, which rounds down. It trusts Pascal's rule and `Nat.choose_one_right` as Mathlib proves them. `binomial_small` covers three exponents, not every `k`. Axioms of the pairs column: {{fact 34-combinatorics/examples/SecondColumn axioms}}.
:::

:::from-code
A program computes `n.choose k` with a table built by Pascal's rule, each row from the row before it, never by listing subsets: listing takes time proportional to their number. The `#eval` of `Finset.powersetCard` lists them, which is fine for four elements and hopeless for forty. It is the difference between a popcount filter over all masks and a dynamic-programming table (a table whose entries are computed from entries already filled in).
:::

:::from-math
`Finset.card_powersetCard` is the bridge between the two definitions: `Nat.choose` by its three rows, and the number of k-subsets. The binomial theorem is `add_pow` (card in `demos/BinomialCards.lean`), stated for any commutative semiring (a type with `+` and `*` that obey the usual laws, without subtraction, such as ℕ); its coefficient carries a cast `↑` because `n.choose m` is a natural number and the ring need not be ℕ. In Mathlib's files you will see `#s` for `s.card` after `open Finset` (`demos/OpenFinsetPrint.lean`).
:::

## IN YOUR EDITOR

Open `math/chapters/34-combinatorics/examples/BinomialSmall.lean` and put the cursor at the end of the `fin_cases hk` line. The Infoview shows one goal per element of `Finset.range 3`, each with `x` still in its context:

:::state 34-combinatorics/examples/BinomialSmall@c1 after

Move the cursor to the line before and compare: one goal with `k` and `hk`, then several goals with neither. Then check this lesson's exercises from the repository root:

```sh
./prove check 34-05
```

To check the worked file on its own, run `./prove check math/chapters/34-combinatorics/examples/BinomialSmall.lean`. You should see:

:::expected 34-combinatorics/examples/BinomialSmall

## PRACTICE

**Warm-up** (`34-05-ex1`): row 3 of the triangle reads the same from both ends. Split `k ∈ Finset.range 4` with `fin_cases`, then let `decide` close every goal.

**Core** (`34-05-ex2`): the hockey stick over `Finset.range (n + 1)`, by induction with Pascal's rule. The file imports only a few Mathlib modules, so the library's column sum does not exist there.

**Read the proof state** (`34-05-st`, off the clock): a teammate's `fin_cases` draft stops at one case. Count its goals, read what replaced `k`, name the variable that stopped `decide`, then write the proof.

:::exercises

## EXPLAIN IT

Open `math/chapters/34-combinatorics/NOTES.md` (run `./prove notes 34` first if it does not exist yet) and answer the three prompts under 34-05, about the Core exercise, the hockey stick.

Compare your answers with "34-05 check your explanation" in `math/chapters/34-combinatorics/HINTS.md`.

## CARDS

```card
id: 34-05-a
q: What does `decide` need before it can close a goal? Give a failing example for each condition.
a: A closed statement (`n.choose 1 = n` with a variable `n` fails), a `Decidable` instance (a subset claim about `Set ℕ` fails) and an evaluation small enough to finish within the default limits (`(Finset.range 10).powerset.card = 1024` passes the default recursion limit).
```

```card
id: 34-05-b
q: State Pascal's rule, and say which (k + 1)-subsets of {0, …, n} each term on the right counts.
a: `(n + 1).choose (k + 1) = n.choose k + n.choose (k + 1)`; `n.choose k` counts those that contain n (the other k come from {0, …, n − 1}), `n.choose (k + 1)` those that leave n out.
```
