---
id: 34-01
title: Finite sets and their sizes
minutes: 40
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [Finset, Finset.card, "{a, b, c}", "#s", Finset.range, Finset.powerset, Finset.mem_range, Finset.card_range, Finset.card_le_card, Finset.card_powerset, Set.ncard]
requires: []
lens: both
lab: proof-theater
lab_model: 34-combinatorics/examples/SixteenSubsets
figures: [I140, I3401, I3405]
recall: [32-05-b, 10-02-a, 31-03-a]
skills: [search, adversarial-inputs, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. Which questions a program can ask a `Set`, and which need a `Finset` ({{lesson 32-05}}): a `Set` is a wrapped predicate ({{lesson 32-01}}), not a list of elements, and this chapter works in the type that stores its elements. What `decide` needs ({{lesson 10-02}}): a closed statement, which is what a question about two concrete finite sets is. And which tool closes which goal ({{lesson 31-03}}): once the size lemmas have done their work, the lab's last goal is arithmetic on numerals.

## COMMIT

This chapter counts things, and programs lean on counts more often than it seems: more keys than buckets must collide ({{lesson 34-03}}), a loop's running total is a sum ({{lesson 34-02}}), and the settings of a 64-bit flag word fall into groups by how many flags are on (the chapter's review). Counting needs a collection you can count. In {{lesson 32-05}} a `Set` refused to be counted; this chapter works in the type that can be, the one 32-05 previewed: `Finset ℕ`, read "finite set of natural numbers". `s.card` is read "the size of s" (or "card s"). Two predictions before you meet it properly.

The first is about the lab's proof, which counts the subsets of `Finset.range 4`, the numbers 0, 1, 2 and 3. Its goal is `(Finset.range 4).powerset.card = 16`: the subsets, counted. Two library facts do the counting: {{name Finset.card_powerset}} says a finite set `s` has `2 ^ s.card` subsets (`^` is read "to the power"), and {{name Finset.card_range}} says `Finset.range n` has `n` elements.

```commit
id: a
kind: choice
prompt: On the goal `(Finset.range 4).powerset.card = 16`, the proof runs `rw [Finset.card_powerset, Finset.card_range]`, which replaces each size by what the lemma says. What happens next?
choice: x | Both sides are now 16, and `rw` closes the goal. | misc=rw-evaluates
choice: z | `rw` computes the power, and `16 = 16` is left for `rfl`. | misc=rw-evaluates
choice: y | A goal is left: a power of 2 on one side, 16 on the other. | correct
feedback: x | `rw` replaces a term by an equal one and then checks whether the two sides are now the same term. `2 ^ 4` and `16` are equal numbers but different terms until something computes the power, and `rw` computes nothing.
feedback: z | `rw` never computes: it only replaces. The power stays a power, and the goal compares it with 16.
feedback: y | Right. The rewrites replace the two sizes, and the goal that remains compares a power of 2 with 16. `rw` does not evaluate the power; the lab's last line does.
```

Now a question {{lesson 32-05}} left open. Running code cannot count a `Set`, but a proof can still measure one, with Mathlib's {{name Set.ncard}}. Each type has a lemma saying that a subset is no bigger than the set around it: {{name Finset.card_le_card}} for finite sets, `Set.ncard_le_ncard` for sets. In both, `s ⊆ t` (read "s is a subset of t", typed `\sub`) gives "the size of `s` is at most the size of `t`".

```commit
id: b
kind: choice
prompt: Which of the two lemmas, `Finset.card_le_card` or `Set.ncard_le_ncard`, asks you for a proof that a set is finite?
choice: x | `Finset.card_le_card`, for finite sets. | misc=M56
choice: y | `Set.ncard_le_ncard`, for sets. | correct
choice: z | Both: comparing sizes always needs finiteness. | misc=M37
choice: w | Neither: `Set.ncard` measures only finite sets. | misc=set-ncard-is-card
feedback: x | On paper, "finite" is a property you prove about a set. Mathlib keeps a separate type for finite sets instead: a `Finset` is finite because of what it is, so its lemma has nothing left to ask.
feedback: y | Right. `Set.ncard` gives every infinite set the junk value 0, so without finiteness the lemma would be false: a three-element set inside an infinite one would have the bigger `ncard`. The `Finset` lemma needs no such hypothesis, because a `Finset` is finite by its type.
feedback: z | The two lemmas look alike, but their types differ, and so do their hypotheses. A `Finset` carries its finiteness in its type, so `Finset.card_le_card` asks only for `s ⊆ t`.
feedback: w | `Set.ncard` measures every set, including infinite ones, which get the junk value 0. That is exactly why its lemma must ask for finiteness: with an infinite `t`, the size of `t` would be 0 while `s` could have three elements.
```

## LAB

Now the first count of the chapter: the subsets of `Finset.range 4`, the finite set {0, 1, 2, 3}, counted by the proof in the lab. `s.powerset`, read "the powerset of s", is the finite set of all subsets of `s`.

:::lab proof-theater model=34-combinatorics/examples/SixteenSubsets caption="What you're looking at: the count of the subsets of Finset.range 4, by two rewrites with size facts from Mathlib and a call to norm_num; predict each goal before you reveal it."
Write down the goal you expect before you reveal it. Before `rw [Finset.card_powerset]`: the lemma says how many subsets any finite set has; what does the size of the powerset become? Before `rw [Finset.card_range]`: what number replaces the size of `Finset.range 4`? Before `norm_num`: why is the goal still open, when both sides are numbers?
:::

:::reveal a
A goal is left. After the two rewrites the lab shows {{goals 34-combinatorics/examples/SixteenSubsets@s2}}: each size replaced by what its lemma says, and nothing computed. `rw` closes a goal only when its two sides have become the same term, and a power and a numeral are different terms. The lab's last line, `norm_num` ({{lesson 31-03}}), evaluates the power and closes it.
:::

:::reveal b
`Set.ncard_le_ncard`. The two cards, as `#check` prints them:

```lean src=math/chapters/34-combinatorics/demos/SetNotData.lean
/--
info: @Finset.card_le_card : ∀ {α : Type u_1} {s t : Finset α}, s ⊆ t → s.card ≤ t.card
-/
#guard_msgs in
#check @Finset.card_le_card

/--
info: @Set.ncard_le_ncard : ∀ {α : Type u_1} {s t : Set α},
  s ⊆ t → autoParam t.Finite Set.ncard_le_ncard._auto_1 → s.ncard ≤ t.ncard
-/
#guard_msgs (whitespace := lax) in
#check @Set.ncard_le_ncard
```

The `Finset` card goes from `s ⊆ t` straight to `s.card ≤ t.card`. The `Set` card has one more hypothesis between them, `t.Finite`, read "t is finite" (the `autoParam` around it is read in the fold below). Without it the lemma would be false, because `Set.ncard` gives an infinite set the junk value 0, which REASON proves for the set of all natural numbers. A `Finset` carries its finiteness in its type, so its lemma asks for nothing of the kind.
:::

:::misconception M37 src=math/chapters/34-combinatorics/demos/SetNotData.lean
`({1, 2, 3} : Finset ℕ)` and `({1, 2, 3} : Set ℕ)` look the same, but their types differ, so `Finset` fields and lemmas do not apply to the second. Even the size lemmas come in two families with different hypotheses, as the two cards of commit b show. A lemma that looks like your goal applies only when its types are your goal's types.
:::

:::deeper
Reading the two cards. `∀ {α : Type u_1} {s t : Finset α}` is "for any type `α` of elements and any two finite sets of them": `α` is any type of elements, and `u_1` is a universe level, which you can ignore. The braces mean Lean fills these in from the goal. `autoParam t.Finite Set.ncard_le_ncard._auto_1` is a hypothesis `t.Finite` that Lean first tries to prove by itself, with a tactic the library names, and asks you for when it cannot.
:::

## REASON

### What a Finset is

If you picked `Finset.card_le_card` in commit b, you read "finite" as a property to prove about a set, as a textbook does; Mathlib builds it into a type. (If you expected `rw` to finish the count in commit a, "Counting subsets" below comes back to it.) Here is what that type holds:

```lean src=math/chapters/34-combinatorics/demos/FinsetIsData.lean
/--
info: structure Finset.{u_3} (α : Type u_3) : Type u_3
number of parameters: 1
fields:
  Finset.val : Multiset α
  Finset.nodup : self.val.Nodup
constructor:
  Finset.mk.{u_3} {α : Type u_3} (val : Multiset α) (nodup : val.Nodup) : Finset α
-/
#guard_msgs in
#print Finset
```

Read only the two lines under `fields:`. The rest is bookkeeping: `.{u_3}` is a universe level, which you can ignore, and `constructor:` names the function that builds a `Finset` from its fields. A *structure* bundles named components, like a tuple whose parts have names, here `(val, nodup)`; `α` is the type of the elements. A `Finset α` has two fields:

- `val` is a **multiset**: a finite list of elements in which the order does not count. `[1, 2]` and `[2, 1]` are the same multiset; `[1, 1, 2]` is a different one, because a multiset still counts repeats.
- `nodup` is a proof that `val` has **no duplicates**: no element appears twice.

So a `Finset` is finite data, a list without repeats, read up to order, and its size `s.card` is the length of that list, which Lean computes. Inserting a value already there changes nothing:

:::fold Write something before opening: what does `#eval ({1, 1, 2} : Finset ℕ).card` print?
{{fact 34-combinatorics/demos/FinsetIsData#dupCard eval}}. Ask Lean for the set itself and it prints {{fact 34-combinatorics/demos/FinsetIsData#dup eval}}: one element per value. Writing a value twice does not put it in twice; a list would keep both copies.
:::

And order is forgotten, as `decide` confirms:

```lean src=math/chapters/34-combinatorics/demos/FinsetIsData.lean
/-- Two finite sets written in different orders. Are they equal? -/
theorem order_forgotten : ({3, 1, 2} : Finset ℕ) = {1, 2, 3} := by
  decide
```

:::familiar code
If you program, a `Finset` is like a set type in your standard library, whose equality ignores order and repeats, with one difference: it is an immutable value. "Adding" an element builds a new `Finset`; nothing changes in place.
:::

:::familiar math
If you write proofs, a `Finset` is a finite set given as data: not a subset of some ambient set picked out by a property, but the list of its elements. Its size is defined as the length of that underlying list, so for a concrete finite set Lean can evaluate it; for an arbitrary `s` you reason with lemmas, as on paper.
:::

### Finset and Set, side by side

`↑s`, read "s as a set" (typed `\u`), turns a `Finset` `s` into the `Set` of its elements. The figure and the table compare the two types:

:::figure I140 caption="What you're looking at: a Finset drawn as a card holding a list of different elements, and a Set drawn as a fenced membership test; ↑ turns the first into the second, and going back needs a finiteness proof." misread="a `Finset` is a `Set` with a size field"

In {{lesson 32-01}} a `Set ℕ` was a predicate in a box: a one-field structure around a function from numbers to propositions, "this number is in the set". It has no list inside, it can say yes to infinitely many numbers, and {{lesson 32-05}} showed that no code can count it.

| | `Set ℕ` | `Finset ℕ` |
|---|---|---|
| what it is | a predicate `ℕ → Prop`, in a one-field box | a list without repeats, read up to order |
| infinite allowed | yes | no |
| `#eval` prints it | no (below) | yes |
| size | `Set.ncard`, with a junk value | `s.card`, computed |
| turning into the other | needs a proof that it is finite | `↑s`, always |

`#eval` cannot print a `Set`, because there is nothing to print, and `.card` on a `Set` is refused for the same reason (its error is read at the end of REASON):

```lean src=math/chapters/34-combinatorics/demos/SetNotData.lean
/--
error: Could not synthesize a `ToExpr`, `Repr`, or `ToString` instance for type
  Set ℕ
-/
#guard_msgs in
#eval ({1, 2, 3} : Set ℕ)
```

Mathlib measures sets with `Set.ncard`. Like division by zero ({{lesson 12-03}}), it is *total*: defined on every set, so an infinite set gets some value, the junk value 0. {{name Set.univ}} (all natural numbers) is one:

```lean src=math/chapters/34-combinatorics/demos/SetNotData.lean
/-- The set of all natural numbers, measured with `Set.ncard`. What number comes out? -/
theorem ncard_univ_nat : (Set.univ : Set ℕ).ncard = 0 :=
  Set.Infinite.ncard Set.infinite_univ
```

That is why lemmas about `Set.ncard` ask for finiteness, as `Set.ncard_le_ncard` did in commit b. Going from a `Finset` to a `Set` is always possible, with `↑s`; the way back needs a proof that the set is finite (`Set.Finite.toFinset`).

:::misconception M56 src=math/chapters/34-combinatorics/demos/FiniteForms.lean
A textbook has one notion of set, and "finite" is a property of some sets. Mathlib keeps a separate type for finite sets, because a size you can compute is worth a type of its own, and it connects the two with bridge lemmas. One of them says that measuring `↑s` with `Set.ncard` gives `s.card`:

```lean src=math/chapters/34-combinatorics/demos/FiniteForms.lean
/-- info: @Set.ncard_coe_finset : ∀ {α : Type u_1} (s : Finset α), (↑s).ncard = s.card -/
#guard_msgs in
#check @Set.ncard_coe_finset
```
:::

### Finset.range n starts at 0

The finite set this chapter uses most is `Finset.range n`, read "range n": the natural numbers below `n`.

:::figure I3401 caption="What you're looking at: the members of Finset.range n as filled dots from 0 to n − 1 on a number line, and n itself as a hollow dot outside the set." misread="`Finset.range n` runs from 1 to n"

`Finset.range 5` is {{fact 34-combinatorics/demos/FinsetIsData#range5 eval}}: it starts at 0 and stops before 5. Two lemmas say this in general, one about membership and one about size:

```lean src=math/chapters/34-combinatorics/demos/SizeLemmas.lean
/-- info: Finset.card_range (n : ℕ) : (Finset.range n).card = n -/
#guard_msgs in
#check Finset.card_range

/-- info: @Finset.mem_range : ∀ {n m : ℕ}, m ∈ Finset.range n ↔ m < n -/
#guard_msgs in
#check @Finset.mem_range
```

`m ∈ Finset.range n` holds exactly when `m < n`, so the members are 0, 1, …, n − 1, and there are `n` of them: `#eval (Finset.range 5).card` prints {{fact 34-combinatorics/demos/RangeSize#range5Card eval}}. If you expected 1 to `n`, read {{name Finset.mem_range}} twice.

### Comparing sizes without counting

The third size lemma, `Finset.card_le_card`, is the one of commit b: if `s ⊆ t`, then `s.card ≤ t.card` (the name reads "card is at most card"). It turns a question about sizes into one about membership.

```lean src=math/chapters/34-combinatorics/examples/RangeSubset.lean
/-- The size of `Finset.range 3` is at most the size of a set that contains it. -/
theorem range_three_le : (Finset.range 3).card ≤ ({0, 1, 2, 7} : Finset ℕ).card := by
  apply Finset.card_le_card -- @at r1
  decide -- @at r2
```

After `apply`, the goal is the subset:

:::state 34-combinatorics/examples/RangeSubset@r1 after

That is a closed question about two concrete finite sets, so `decide` evaluates it ({{lesson 10-02}}), and neither size is counted. If the subset is false, `apply` still succeeds, but the goal it leaves is false and no tactic can close it, even when the sizes compare; the read-the-state item shows a teammate stuck there.

### Counting subsets

Back to the lab. By `Finset.card_powerset`, a finite set has 2 to the power of its size subsets. The two panels below count them twice: once as on/off flags (bits), once as subsets.

:::figure I3405 caption="What you're looking at: one yes/no choice per element of {0, 1, 2, 3}, drawn as a tree; each path ends in a four-bit mask, bit i on when i is in the subset, and each level doubles the paths." misread="a subset is an ordered list of its elements"

:::two-handed code name="the flag masks"
A permissions field with four on/off flags, numbered 0 to 3, is a subset of `Finset.range 4`: the set of flags that are on. Reading the field as a four-bit mask, as at the leaves of the figure, bit `i` is 1 exactly when flag `i` is in the subset.

Each bit is set or not, independently of the others, so the masks are all the ways to make four on/off choices, and the choices multiply. `#eval (Finset.range 4).powerset.card` prints {{fact 34-combinatorics/demos/FinsetIsData#pow4Card eval}}, and `card_subsets_range_four` proves it for good.
:::

:::two-handed math name="the subsets of a set"
For any finite set `s`, the number of subsets is `2 ^ s.card`, the textbook count, as Mathlib states it:

```lean src=math/chapters/34-combinatorics/demos/SizeLemmas.lean
/-- info: @Finset.card_powerset : ∀ {α : Type u_1} (s : Finset α), s.powerset.card = 2 ^ s.card -/
#guard_msgs in
#check @Finset.card_powerset
```

For `Finset.range 3` you can see every subset, `∅` (read "the empty set") included:

```lean src=math/chapters/34-combinatorics/demos/FinsetIsData.lean
/-- info: {∅, {0}, {1}, {0, 1}, {2}, {0, 2}, {1, 2}, {0, 1, 2}} -/
#guard_msgs in
#eval (Finset.range 3).powerset
```

There are {{fact 34-combinatorics/demos/FinsetIsData#pow3Card eval}} of them, two to the power three.
:::

In the lab, after both rewrites the goal was {{goals 34-combinatorics/examples/SixteenSubsets@s2}}. Every size is gone; arithmetic is left. `rw` closes a goal only when its two sides become the same term, and a power of a numeral and the numeral it equals are different terms until someone computes the power: a job for `norm_num` ({{lesson 31-03}}), which evaluates arithmetic on numerals. If you picked "`rw` closes the goal" in commit a, you read `rw` as "simplify until done"; it only replaces.

:::lean src=math/chapters/34-combinatorics/demos/SizeLemmas.lean
After `rw [Finset.card_powerset, Finset.card_range]` on the lab's statement, the goal above is still open, as `demos/SizeLemmas.lean` pins with `#guard_msgs`. The closing check of `rw` does not evaluate the power.
:::

Why not `decide`? It does not run compiled code: Lean unfolds the definitions symbolically, step by step, and the depth of that unfolding grows with the number of subsets. Already for the subsets of `Finset.range 10` it passes `maxRecDepth`, Lean's default limit on how deep the unfolding may go (`demos/DecideLimits.lean` pins the message). The limit is a setting, and the same file passes the count once it is raised, but {{lesson 34-05}} explains why a proof is the better fix. The lemma counts without building any subset.

### The `#s` you will see in Mathlib

Most Mathlib files write `open Finset` first, and then Lean prints sizes differently:

```lean src=math/chapters/34-combinatorics/demos/OpenFinsetPrint.lean
/-- info: (Finset.range 3).card : ℕ -/
#guard_msgs in
#check (Finset.range 3).card

/-- info: #(range 3) : ℕ -/
#guard_msgs in
open Finset in
#check (Finset.range 3).card
```

`#(range 3)` is the same function, `Finset.card`, in Mathlib's notation, with `range` short for {{name Finset.range}}. This course never opens `Finset`, so Lean prints back what you wrote. In Mathlib's sources, read `#s` as "the size of s".

### The error, read

:::read-the-error 34-combinatorics/demos/SetHasNoCard
- Lean underlines `card`, after the dot, on line {{fact 34-combinatorics/demos/SetHasNoCard first_error_line}}: the field, not the braces.
- "Invalid field `card`": Lean reads `x.card` as `Set.card x`, because `x` has type `Set ℕ`, and no such function exists: "the environment does not contain" it.
- The real cause is the type after the colon, `Set ℕ`. Nothing is wrong with `.card` on a `Finset`.
- The fix: write `Finset ℕ` when you mean finite data. For a set that really is a `Set`, use `Set.ncard`, and remember its junk value.
:::

:::paper
The subsets of {0, 1, 2, 3}. A subset is fixed by four yes/no choices, one per element: is 0 in it, is 1, is 2, is 3? Each choice can go either way, independently of the others, and different choices give different subsets. So the number of subsets is 2 · 2 · 2 · 2, the product of the number of options for each choice, which is 2 to the power of the size of the set.
:::

:::not-proved
`card_subsets_range_four` counts the subsets of one four-element `Finset`, `Finset.range 4`. It says nothing about `Set.ncard`, about sets that are not finite, or about other sizes. For the general count it trusts the library theorem `Finset.card_powerset`, whose proof the kernel checked when Mathlib was built; this file does not reprove it. Axioms: {{fact 34-combinatorics/examples/SixteenSubsets axioms}}.
:::

:::from-code
Equality ignores order, but printing does not. `#eval ({3, 1, 2} : Finset ℕ)` prints {{fact 34-combinatorics/demos/PrintOrder#written312 eval}}, and `#eval ({1, 2, 3} : Finset ℕ)` prints {{fact 34-combinatorics/demos/PrintOrder#written123 eval}}, though `order_forgotten` proves the two equal. The printer shows the list inside, in the order it was built. Like a hash set's iteration order, it says nothing about equality.
:::

:::from-math
Mathlib has three ways to say "finite": a `Finset α`, a set `s : Set α` with a proof of `s.Finite`, and a type `α` with an instance `[Fintype α]`, whose size is `Fintype.card α`. Bridge lemmas connect them (`Set.Finite.toFinset`, `Set.ncard_coe_finset`; cards in `demos/FiniteForms.lean`). This chapter works with `Finset`; {{lesson 34-04}} uses `Fintype` for the vertices of a graph.
:::

:::deeper
A `Multiset` is a quotient, in the sense of {{lesson 32-05}}'s `Quotient`: lists, with two lists identified when one is a permutation of the other.

```lean src=math/chapters/34-combinatorics/demos/FiniteForms.lean
/--
info: def Multiset.{u} : Type u → Type u :=
fun α => Quotient (List.isSetoid α)
-/
#guard_msgs in
#print Multiset
```

`List.isSetoid` is the relation "is a permutation of". A `Finset` adds the proof that the list has no duplicates. Equality of two finite sets is decidable whenever equality of their elements is, which is why `decide` could prove `order_forgotten`:

```lean src=math/chapters/34-combinatorics/demos/FiniteForms.lean
/-- info: @Finset.decidableEq : {α : Type u_1} → [DecidableEq α] → DecidableEq (Finset α) -/
#guard_msgs in
#check @Finset.decidableEq
```

For a `Set`, `decide` cannot even start: `demos/DecideLimits.lean` shows it fail to find a `Decidable` instance for a subset question between two `Set` literals. Comparing two predicates on ℕ would mean checking infinitely many numbers.
:::

## IN YOUR EDITOR

Open `math/chapters/34-combinatorics/examples/SixteenSubsets.lean` and put the cursor at the end of the `rw [Finset.card_range]` line, line {{fact 34-combinatorics/examples/SixteenSubsets#s2 line}}. The Infoview shows:

:::state 34-combinatorics/examples/SixteenSubsets@s2 after

No size is left in the goal, only numerals. Move the cursor down a line and the goal closes. Then check this lesson's exercises from the repository root:

```sh
./prove check 34-01
```

To check the worked file on its own, run `./prove check math/chapters/34-combinatorics/examples/SixteenSubsets.lean`. You should see:

:::expected 34-combinatorics/examples/SixteenSubsets

## PRACTICE

**Warm-up** (`34-01-ex1`): two blank proofs, the number of subsets of `Finset.range 12` and a size comparison through a subset.

**Core** (`34-01-ex2`): write `CoversBelow s n`, "s contains every natural number below n", and prove the theorems that test it on sets whose answer you know, including the from-one misreading of `Finset.range`.

**Read the proof state** (`34-01-st`, off the clock): a teammate applied the subset lemma to a true statement and got stuck. Find the step that made the goal false, and the element that is missing, then prove the statement another way.

:::exercises

## EXPLAIN IT

Open `math/chapters/34-combinatorics/NOTES.md` (run `./prove notes 34` first if it does not exist yet) and answer the three prompts under 34-01, about the Core exercise (`34-01-ex2`).

Compare your answers with "34-01 check your explanation" in `math/chapters/34-combinatorics/HINTS.md`.

## CARDS

```card
id: 34-01-a
q: What are the two fields of a `Finset`, and what does each guarantee?
a: `val`, a multiset: a finite list whose order does not count. `nodup`, a proof that the list has no duplicates. Together: finite data, each element once, so `s.card` can be computed.
```

```card
id: 34-01-b
q: Which numbers are in `Finset.range 5`, and what is its size?
a: 0, 1, 2, 3 and 4: it starts at 0 and stops before 5 (`Finset.mem_range`: `m ∈ Finset.range n ↔ m < n`). Its size is 5, as `Finset.card_range` says for every `n`.
```
