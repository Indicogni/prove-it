---
id: 34-04
title: Double counting
minutes: 42
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [Finset.sum_comm, Finset.card_eq_sum_ones, Finset.sum_const, smul_eq_mul, Finset.univ, Finset.card_univ, Fintype.card, SimpleGraph, SimpleGraph.degree, SimpleGraph.edgeFinset, SimpleGraph.sum_degrees_eq_twice_card_edges]
requires: []
lens: both
lab: proof-theater
lab_model: 34-combinatorics/examples/PairsTwoWays
figures: [I108, I3404]
recall: [34-02-b, 34-03-a, 08-04-b]
skills: [search, adversarial-inputs, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back first: one from {{lesson 34-02}} on peeling off the last term of a sum, one from {{lesson 34-03}} on what the pigeonhole lemma asks you to prove, and one from {{lesson 08-04}} on reading the atoms in an `omega` failure. The first matters most: this lesson rewrites sums again, and its proofs turn one sum into another before any arithmetic is left.

## COMMIT

Both questions can be answered with pencil and paper. The first uses the subsets of `Finset.range 4` from {{lesson 34-01}}: the finite set of the numbers 0, 1, 2 and 3. A *pair* here is an element together with a subset that contains it.

```commit
id: a
kind: number
prompt: Look at every subset A of `Finset.range 4`, and at every element x of A. Count the pairs (x, A) where x lies in A. For example, (2, {0, 2}) is one such pair, and (1, {0, 2}) is not. How many pairs are there?
answer: {{fact 34-combinatorics/demos/SubsetIncidences#bySubsets eval}}
band: exact | Right. You can reach it two ways: add up the sizes of all the subsets, or count, for each element, the subsets that contain it. Both ways count the same pairs, so they agree.
band: close | Close, but a count of pairs is exact. Try it one element at a time: how many subsets contain 0? The same number contain 1, 2 and 3.
band: low | Too few. A subset with several elements gives several pairs, one for each of its elements, so the pairs outnumber the subsets. | misc=pairs-are-subsets
band: =64 | Twice the answer: you counted each pair twice, once from its element and once from its subset. Both ways count the same pairs, so either way alone gives the total; adding the two counts doubles it. | misc=two-counts-differ
band: =16 | That is the number of subsets, not of pairs: a subset is counted once for each element it contains, and the empty subset not at all. | misc=pairs-are-subsets
band: high | Too many. Each pair (x, A) counts once. If you counted a pair once for x and again for A, you counted it twice: one collection has one size, whichever way you add it up. | misc=two-counts-differ
band: other | Not quite. Count one element at a time: how many subsets contain 0? The same number contain 1, 2 and 3, and the pairs are those four counts added up.
```

```commit
id: b
kind: choice
prompt: At a party, some pairs of guests shake hands, each pair at most once. Nobody shakes their own hand. Which of these numbers must be even, whatever happened at the party?
choice: x | The number of handshakes. | misc=handshakes-even
choice: z | The number of guests who shook at least one hand. | misc=active-guests-even
choice: y | The total of everyone's handshake counts. | correct
feedback: x | A handshake needs two people, but nothing pairs up the handshakes themselves. Three guests who all shake hands with each other make three handshakes, an odd number. What is even is the total that counts every handshake from both sides.
feedback: y | Right. Each handshake is counted once by each of its two guests, so the sum is twice the number of handshakes.
feedback: z | Every handshake involves two guests, but one guest can take part in several. Three guests who all shake hands with each other: three guests shook at least one hand, an odd number.
```

## LAB

The lab proves, for every `n`, that the two ways of counting commit a's pairs agree. "The subsets of `Finset.range n` that contain `x`" is written `(Finset.range n).powerset.filter (fun A => x ∈ A)`: read `s.filter p` as "the elements of `s` for which `p` holds". Lean prints it `{A ∈ (Finset.range n).powerset | x ∈ A}`. Three library facts do most of the work, one sentence each. `Finset.card_filter` writes the size of a filtered set as a sum of ones and zeros over the whole set: 1 for each element that passes, 0 for each that does not. {{name Finset.sum_comm}} swaps the order of a double sum. {{name Finset.card_eq_sum_ones}} writes a size as a sum of ones. REASON shows their cards.

:::lab proof-theater model=34-combinatorics/examples/PairsTwoWays caption="What you're looking at: commit a's pairs counted by subsets and by elements, for every n, with Lean's goal after each step. Step with Next and Previous, or the arrow keys."
Before `simp only [Finset.card_filter]`, say which side changes and what one of its terms becomes. Before `rw [Finset.sum_comm]`, say which sum will end up outside. After `intro A hA`, the goal is about one subset `A`: what does its right side count, and why is that `A`'s size? After `rw [Finset.sum_ite_mem]`, what set does the sum run over now?
:::

:::reveal a
There are {{fact 34-combinatorics/demos/SubsetIncidences#bySubsets eval}} pairs. The demo file `demos/SubsetIncidences.lean` counts them twice. Subset by subset, it adds up the sizes:

```lean src=math/chapters/34-combinatorics/demos/SubsetIncidences.lean
#eval ∑ A ∈ (Finset.range 4).powerset, A.card
```

Element by element, it counts the subsets that contain each element and adds those counts:

```lean src=math/chapters/34-combinatorics/demos/SubsetIncidences.lean
#eval ∑ x ∈ Finset.range 4, ((Finset.range 4).powerset.filter (fun A => x ∈ A)).card
```

The two lines print {{fact 34-combinatorics/demos/SubsetIncidences#bySubsets eval}} and {{fact 34-combinatorics/demos/SubsetIncidences#byElements eval}}. The second way is the quicker one by hand. Exactly half of the subsets contain 0, because removing 0 from a subset that has it, or adding 0 to one that lacks it, matches the two halves one to one: the demo counts {{fact 34-combinatorics/demos/SubsetIncidences#containingZero eval}} of the {{fact 34-combinatorics/demos/FinsetIsData#pow4Card eval}} subsets. The same holds for 1, 2 and 3, and the four equal counts add up to the total. The lab proves that the two ways agree for every `n`, not only for 4.
:::

:::reveal b
The sum of everyone's handshake counts. Every handshake involves two guests, so when each guest reports how many hands they shook, every handshake is reported twice, once from each side. The sum is twice the number of handshakes, and twice a whole number is even. The number of handshakes itself can be odd, and so can the number of guests who shook a hand. REASON turns this into a theorem about graphs.
:::

## REASON

If you picked the number of handshakes, you moved "every handshake has two people" onto the handshakes themselves; the two belongs to each handshake, and doubles the count made from the people's side. This lesson makes one idea precise: count one collection two ways, and the totals agree.

### One collection, added in two orders

Picture a grid. Its rows are indexed by the elements `i` of a finite set `s`, its columns by the elements `j` of a finite set `t`, and a cell holds a mark when some relation `r i j` holds. In the subset count, the rows are the subsets, the columns are the elements, and the mark means "this element lies in this subset".

:::figure I108 caption="What you're looking at: a grid of marks; each row's marks slid out to the right, each column's marks slid down. The bars differ in length, but together they hold the same marks." misread="the two counts are different quantities"

Add the row totals, or the column totals: either way every mark is counted once, so the totals are equal; only the order of adding differs.

:::fold Write something before opening: the argument needs the grid to be finite. Where does it use that?
In "add up the row totals". With infinitely many marks the total is infinite, and ℕ has no value for it, so there is no equation to state. For counts, where every entry is 0 or 1 or some other non-negative number, the two orders still agree in an extended sense: both totals are infinite, or both are the same number (this is Tonelli's theorem for sums). Only sums with signs, where positive and negative terms can cancel, can give different answers in different orders. That is a question about limits, chapter 35's subject.
:::

Lean needs the marks as numbers: `if r i j then 1 else 0`, read "1 if `r i j` holds, else 0". Row `i` holds `∑ j ∈ t, (if r i j then 1 else 0)` marks. `examples/GridCount.lean` states the two orders of adding:

```lean src=math/chapters/34-combinatorics/examples/GridCount.lean
theorem rows_eq_columns (s t : Finset ℕ) (r : ℕ → ℕ → Prop) [DecidableRel r] :
    ∑ i ∈ s, ∑ j ∈ t, (if r i j then 1 else 0) =
      ∑ j ∈ t, ∑ i ∈ s, (if r i j then 1 else 0) := by
  rw [Finset.sum_comm] -- @at c1
```

`[DecidableRel r]` lets an `if` on `r i j` pick a branch ({{lesson 10-02}}; "Graphs, from zero" says more). The proof is one rewrite with Mathlib's lemma for swapping a double sum:

```lean src=math/chapters/34-combinatorics/demos/CountingLemmas.lean
/--
info: @Finset.sum_comm : ∀ {α : Type u_1} {β : Type u_2} {γ : Type u_3} [inst : AddCommMonoid β] {s : Finset γ}
  {t : Finset α} {f : γ → α → β}, ∑ x ∈ s, ∑ y ∈ t, f x y = ∑ y ∈ t, ∑ x ∈ s, f x y
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_comm
```

`AddCommMonoid β` says the values can be added, in any order, from 0 ({{lesson 34-02}}). The next card turns a real count into a grid, "count the marks in a row": the size of a filtered set is the sum, over the whole set, of 1 for each element that passes and 0 for the rest.

```lean src=math/chapters/34-combinatorics/demos/CountingLemmas.lean
/--
info: @Finset.card_filter : ∀ {ι : Type u_1} (p : ι → Prop) [inst : DecidablePred p] (s : Finset ι),
  {i ∈ s | p i}.card = ∑ i ∈ s, if p i then 1 else 0
-/
#guard_msgs (whitespace := lax) in
#check @Finset.card_filter
```

`{i ∈ s | p i}` is how Lean prints `s.filter p`. Here is the lab's theorem, the pair count of commit a for every `n`, and the goal after its first two steps:

```lean src=math/chapters/34-combinatorics/examples/PairsTwoWays.lean
theorem pairs_counted_two_ways (n : ℕ) :
    ∑ A ∈ (Finset.range n).powerset, A.card =
      ∑ x ∈ Finset.range n, ((Finset.range n).powerset.filter (fun A => x ∈ A)).card := by
  simp only [Finset.card_filter] -- @at q1
  rw [Finset.sum_comm] -- @at q2
```

:::state 34-combinatorics/examples/PairsTwoWays@q2 both

Before the swap, the right side adds column by column: for each element, the marks of the subsets that contain it (`simp only` rewrites under the `∑`, where `rw` cannot; read the renamed `i` as a subset). After the swap it adds row by row, subset by subset. What is left is that each row's marks add up to its subset's size. Four steps get there (cards in `demos/CountingLemmas.lean`).

**One subset at a time.** Two sums are equal when their index sets are equal and their terms agree:

```lean src=math/chapters/34-combinatorics/demos/CountingLemmas.lean
/--
info: @Finset.sum_congr : ∀ {ι : Type u_1} {M : Type u_2} {s₁ s₂ : Finset ι} [inst : AddCommMonoid M] {f g : ι → M},
  s₁ = s₂ → (∀ x ∈ s₂, f x = g x) → s₁.sum f = s₂.sum g
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_congr
```

Both sums run over the powerset, so `apply Finset.sum_congr rfl` proves the first hypothesis by `rfl` and leaves the second:

:::state 34-combinatorics/examples/PairsTwoWays@q3 after

Read it as "every subset `x` has size equal to the sum of its marks". The inner variable became `x_1` because `x` was taken; Lean made the name up. `intro A hA` takes one subset, and `rw [Finset.mem_powerset] at hA` reads `hA` as `A ⊆ Finset.range n`:

```lean src=math/chapters/34-combinatorics/demos/CountingLemmas.lean
/-- info: @Finset.mem_powerset : ∀ {α : Type u_1} {s t : Finset α}, s ∈ t.powerset ↔ s ⊆ t -/
#guard_msgs in
#check @Finset.mem_powerset
```

**From marks to a smaller index set.** Adding `f i` when `i ∈ t`, and 0 otherwise, is a plain sum over `s ∩ t`, read "the elements in both `s` and `t`" (typed `\cap`):

```lean src=math/chapters/34-combinatorics/demos/CountingLemmas.lean
/--
info: @Finset.sum_ite_mem : ∀ {ι : Type u_1} {M : Type u_2} [inst : AddCommMonoid M] [inst_1 : DecidableEq ι] (s t : Finset ι)
  (f : ι → M), (∑ i ∈ s, if i ∈ t then f i else 0) = ∑ i ∈ s ∩ t, f i
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_ite_mem
```

So `rw [Finset.sum_ite_mem]` moves the test "`x ∈ A`" into the index set:

:::state 34-combinatorics/examples/PairsTwoWays@q6 after

The parity argument at the end of REASON crosses the same bridge the other way, from a filtered count to marks, with `Finset.card_filter`.

**Dropping the intersection.** Since `A ⊆ Finset.range n`, the elements in both are those of `A`:

```lean src=math/chapters/34-combinatorics/demos/CountingLemmas.lean
/-- info: @Finset.inter_eq_right : ∀ {α : Type u_1} [inst : DecidableEq α] {s t : Finset α}, t ∩ s = s ↔ s ⊆ t -/
#guard_msgs in
#check @Finset.inter_eq_right
```

`.mpr` is the right-to-left direction of this "if and only if" ({{lesson 05-04}}): from `hA` it gives `Finset.range n ∩ A = A`, and `rw` uses that:

:::state 34-combinatorics/examples/PairsTwoWays@q7 after

**Ones make a size.** The last rewrite reads `Finset.card_eq_sum_ones` backwards: a sum of ones over `A` is `A.card`.

```lean src=math/chapters/34-combinatorics/demos/CountingLemmas.lean
/-- info: @Finset.card_eq_sum_ones : ∀ {ι : Type u_1} (s : Finset ι), s.card = ∑ x ∈ s, 1 -/
#guard_msgs in
#check @Finset.card_eq_sum_ones
```

:::familiar math
This is the finite form of exchanging the order of summation (Fubini's theorem swaps the order of a double integral; this is its discrete case), applied to an indicator function, 1 on the marked cells and 0 elsewhere.
:::

### Graphs, from zero

A *graph* is a set of points, called *vertices*, and links between pairs of them, called *edges*, with no direction. A *simple* graph has no loops (no edge from a vertex to itself) and at most one edge between two vertices. The *degree* of a vertex is the number of edges at it, which in a simple graph is its number of *neighbours*, the vertices it is joined to. In the handshake commit, the guests are the vertices, the handshakes are the edges, and a guest's degree is how many hands they shook.

Mathlib's simple graph records only which pairs are joined: `G.Adj v w`, read "`v` is adjacent to `w`", is a proposition about two vertices, with proofs that it is symmetric and has no loops. There is no separate list of edges: an edge is a pair that `Adj` relates.

:::deeper
The structure, as `#print` shows it (`demos/GraphBasics.lean`):

```lean src=math/chapters/34-combinatorics/demos/GraphBasics.lean
/--
info: structure SimpleGraph.{u} (V : Type u) : Type u
number of parameters: 1
fields:
  SimpleGraph.Adj : V → V → Prop
  SimpleGraph.symm : Std.Symm self.Adj := by
    aesop_graph
  SimpleGraph.loopless : Std.Irrefl self.Adj := by
    aesop_graph
constructor:
  SimpleGraph.mk.{u} {V : Type u} (Adj : V → V → Prop) (symm : Std.Symm Adj := by aesop_graph)
    (loopless : Std.Irrefl Adj := by aesop_graph) : SimpleGraph V
-/
#guard_msgs (whitespace := lax) in
#print SimpleGraph
```

Read the three lines under `fields:`. `Adj` is the relation, `symm` says the relation is symmetric (`Std.Symm`: if `v` is joined to `w`, then `w` is joined to `v`), and `loopless` says it is irreflexive (`Std.Irrefl`: no vertex is joined to itself). `self` is the graph being built, so `self.Adj` is its own relation. The `:= by aesop_graph` part is a proof Mathlib tries for you when you build a graph.
:::

`G.degree v` counts the neighbours of `v`, and `G.edgeFinset` is the edges as a `Finset`. Their cards (`demos/GraphBasics.lean`) have *instance* arguments in square brackets ({{lesson 30-04}}): registered data (or proofs) that Lean finds by search, like a trait implementation ({{lesson 02-05}}). Two matter here:

| Argument | What it provides | What breaks without it |
|---|---|---|
| `[Fintype V]` | a finite list of every vertex: `Finset.univ`, of size `Fintype.card V`; `∑ v, G.degree v`, "the sum over every vertex v", is the sum over it | the sum over every vertex, and a degree that could be infinite |
| `[DecidableRel G.Adj]` | a procedure that answers "are `v` and `w` adjacent?" | listing a vertex's neighbours, so computing a degree |

Only the first is a hypothesis in the mathematical sense: the graph has finitely many vertices, and the theorems below mean nothing without it. `[DecidableRel G.Adj]` is bookkeeping, not a restriction: in a proof every relation can be given such a procedure, so asking for it loses no generality.

:::from-math
The procedure for an arbitrary relation comes from classical logic: `Classical.decRel` (card in `demos/CountingLemmas.lean`) gives every relation a `DecidableRel` instance, which no program can run. Mathlib still asks for the instance as an argument so that the same statement also works for graphs whose adjacency a program can test, and computes with them.
:::

Leave the first one out and Lean cannot read the statement. The demo `demos/HandshakeNeedsFintype.lean` states "the degrees add up to an even number" for a graph on any type `V`, with only the second instance argument:

:::read-the-error 34-combinatorics/demos/HandshakeNeedsFintype
- Lean underlines `G.degree v`, on line {{fact 34-combinatorics/demos/HandshakeNeedsFintype first_error_line}}, inside the statement: the proof is never reached.
- "failed to synthesize instance of type class" means the instance search found nothing. It looked for `Fintype ↑(G.neighborSet v)`, "the neighbours of `v` form a finite type"; this `↑` turns a set into a type, a subtype ({{lesson 32-01}}), not {{lesson 34-01}}'s arrow.
- The second message asks for `Fintype V`, a finite type of vertices, which the sum over every vertex needs.
- The real cause is the missing `Fintype` hypothesis: in an infinite graph a vertex can have infinitely many neighbours. The fix is `[Fintype V]` in the binders, as in `examples/DegreeSum.lean`.
:::

### The handshake lemma

Draw the grid again with vertices as rows and edges as columns, and put a mark where the vertex is an end of the edge.

:::figure I3404 caption="What you're looking at: a small graph and its vertex–edge grid. Every column holds two dots, the edge's two ends; each row's dots, slid out, are that vertex's degree." misread="the degree sum counts each edge once"

Row by row, the marks add up to the sum of the degrees; column by column, each edge has two ends, so twice the number of edges. That is the handshake lemma:

```lean src=math/chapters/34-combinatorics/demos/CountingLemmas.lean
/--
info: @SimpleGraph.sum_degrees_eq_twice_card_edges : ∀ {V : Type u_1} (G : SimpleGraph V) [inst : Fintype V]
  [inst_1 : DecidableRel G.Adj], ∑ v, G.degree v = 2 * G.edgeFinset.card
-/
#guard_msgs (whitespace := lax) in
#check @SimpleGraph.sum_degrees_eq_twice_card_edges
```

:::fold Write something before opening: the graph on four vertices with every possible edge. Add up its degrees, count its edges, and check the lemma.
`Bool × Bool` has exactly four values, a handy four-vertex type, and `⊤` (read "top") is Mathlib's graph with every possible edge. `demos/GraphBasics.lean` evaluates it: {{fact 34-combinatorics/demos/GraphBasics#k4Vertices eval}} vertices, the degrees {{fact 34-combinatorics/demos/GraphBasics#k4Degrees eval}}, one per vertex (the file also proves by `decide` that every vertex has degree 3), and {{fact 34-combinatorics/demos/GraphBasics#k4Edges eval}} edges.
:::

The rest of this lesson is corollaries: rewrite the sum, then do arithmetic.

:::two-handed math name="the even degree sum"
Whatever the graph, its degrees add up to an even number. `examples/DegreeSum.lean`:

```lean src=math/chapters/34-combinatorics/examples/DegreeSum.lean
theorem degree_sum_even {V : Type} [Fintype V] (G : SimpleGraph V) [DecidableRel G.Adj] :
    Even (∑ v, G.degree v) := by
  rw [G.sum_degrees_eq_twice_card_edges] -- @at d1
  exact even_two_mul _ -- @at d2
```

`Even n` ({{lesson 32-01}}) says `n = r + r` for some `r`. After the rewrite the goal is {{goals 34-combinatorics/examples/DegreeSum@d1}}, and `even_two_mul` (`demos/DoubleCountingCards.lean`) says `Even (2 * a)` for every `a`; the underscore lets Lean find `a`.
:::

:::two-handed code name="the adjacency list"
A program stores the same graph as an adjacency list: position `v` holds the neighbours of vertex `v`. `examples/AdjacencyList.lean`:

```lean src=math/chapters/34-combinatorics/examples/AdjacencyList.lean
def adj : List (List ℕ) := [[1, 2], [0, 2, 3], [0, 1], [1]]
```

```lean src=math/chapters/34-combinatorics/examples/AdjacencyList.lean
def edges : List (ℕ × ℕ) := [(0, 1), (0, 2), (1, 2), (1, 3)]
```

The lists have lengths {{fact 34-combinatorics/examples/AdjacencyList#degrees eval}}, the degrees, and hold {{fact 34-combinatorics/examples/AdjacencyList#lengths eval}} entries in all, while `edges` has {{fact 34-combinatorics/examples/AdjacencyList#edgeCount eval}}. Every edge appears in two neighbour lists, once under each end: the file checks that for every edge, and the check prints {{fact 34-combinatorics/examples/AdjacencyList#bothEnds eval}}. The file also proves `lengths_eq_twice_edges` by `decide`, for this one graph. The handshake lemma is the same statement for every finite graph at once, which no evaluation can check.
:::

The same lemma counts the edges of a graph where every vertex has `d` neighbours. `examples/RegularEdges.lean` states it:

```lean src=math/chapters/34-combinatorics/examples/RegularEdges.lean
theorem two_mul_card_edges_of_regular {V : Type} [Fintype V] (G : SimpleGraph V)
    [DecidableRel G.Adj] (d : ℕ) (h : ∀ v, G.degree v = d) :
    2 * G.edgeFinset.card = Fintype.card V * d := by
  have hs := G.sum_degrees_eq_twice_card_edges -- @at r1
  simp only [h, Finset.sum_const, Finset.card_univ, smul_eq_mul] at hs -- @at r2
  omega -- @at r3
```

Here is `hs` before and after the second line:

:::state 34-combinatorics/examples/RegularEdges@r2 both

The `simp only` line rewrites `hs` with four facts, in whatever order they apply. `h` replaces each `G.degree v` by `d`. {{name Finset.sum_const}} turns a sum of a constant `b` over `s` into `s.card • b`, where `•` (typed `\smul`) is scalar multiplication, Mathlib's `smul`: `b` added `n` times, which {{name smul_eq_mul}} makes `n * b` on ℕ. {{name Finset.card_univ}} replaces the size of {{name Finset.univ}} by `Fintype.card V`. (Cards: `demos/CountingLemmas.lean`, `demos/DoubleCountingCards.lean`.) What is left is linear in two atoms, `G.edgeFinset.card` and the product `Fintype.card V * d`, one unknown number each to `omega` ({{lesson 07-05}}).

### Parity of a count

One more argument, behind "the vertices of odd degree come in an even number", in two halves. The count of odd terms is a sum of ones and zeros, and each one or zero is its term's remainder mod 2: so the count is the sum of the remainders. And that sum, taken mod 2, is the sum itself taken mod 2, because a sum mod `n` can be computed from its terms mod `n`:

```lean src=math/chapters/34-combinatorics/demos/CountingLemmas.lean
/--
info: @Finset.sum_nat_mod : ∀ {ι : Type u_1} (s : Finset ι) (n : ℕ) (f : ι → ℕ), (∑ i ∈ s, f i) % n = (∑ i ∈ s, f i % n) % n
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_nat_mod
```

So the count of odd terms and the sum have the same parity. `examples/OddCount.lean` proves it for any finite set of natural numbers:

```lean src=math/chapters/34-combinatorics/examples/OddCount.lean
theorem odd_count_parity (s : Finset ℕ) :
    (s.filter (fun i => Odd i)).card % 2 = (∑ i ∈ s, i) % 2 := by
  rw [Finset.card_filter] -- @at o1
  have hv : ∀ i, (if Odd i then 1 else 0) = i % 2 := by -- @at o2
    intro i
    by_cases h : Odd i -- @at o3
    · simp only [h, ite_true] -- @at o4
      exact (Nat.odd_iff.mp h).symm -- @at o5
    · simp only [h, ite_false] -- @at o6
      exact (Nat.even_iff.mp (Nat.not_odd_iff_even.mp h)).symm -- @at o7
  simp only [hv] -- @at o8
  have hmod := Finset.sum_nat_mod s 2 (fun i => i) -- @at o9
  omega -- @at o10
```

`Finset.card_filter` writes the count as a sum of marks. The helper `hv` is the per-term bridge, by cases ({{lesson 05-06}}): `simp only [h, ite_true]` picks the branch that `h` decides; for an odd `i`, {{name Nat.odd_iff}} gives `i % 2 = 1`, and otherwise `Nat.not_odd_iff_even` gives `Even i`, which {{name Nat.even_iff}} makes `i % 2 = 0`:

```lean src=math/chapters/34-combinatorics/demos/CountingLemmas.lean
/-- info: @Nat.odd_iff : ∀ {n : ℕ}, Odd n ↔ n % 2 = 1 -/
#guard_msgs in
#check @Nat.odd_iff

/-- info: @Nat.not_odd_iff_even : ∀ {n : ℕ}, ¬Odd n ↔ Even n -/
#guard_msgs in
#check @Nat.not_odd_iff_even
```

`simp only [hv]` rewrites every mark under the sum, the first half:

:::state 34-combinatorics/examples/OddCount@o8 after

`hmod`, `Finset.sum_nat_mod` at this set, is the second half; to `omega` each sum is an atom, and `hmod` relates their remainders.

:::paper
Let G be a finite simple graph with vertex set V and edge set E. Count the pairs (v, e) with v an end of e. For a fixed vertex v, the edges at v go to its neighbours, so there are deg(v) such pairs; summing over v gives Σ deg(v). For a fixed edge e, there are exactly two such vertices, its two ends, which differ because G has no loops; summing over e gives 2·|E|. Both sums count the same finite set of pairs, so Σ deg(v) = 2·|E|.
:::

:::not-proved
The graph theorems are about finite simple graphs only: finitely many vertices, no loops, no repeated edges; a loop in a multigraph would count twice at one vertex. Nothing here is about a graph stored in a program, such as the adjacency list, until someone proves its lists describe a {{name SimpleGraph}}. The graph proofs trust Mathlib's handshake lemma; `pairs_counted_two_ways` and `odd_count_parity` are proved from their cards, and the second says only that the count and the sum have the same parity. Axioms of the double count: {{fact 34-combinatorics/examples/PairsTwoWays axioms}}.
:::

:::from-code
An adjacency matrix of an undirected graph is symmetric, `M[v][w] = M[w][v]`, and its diagonal is zero for a simple graph: those are `symm` and `loopless`. An edge is an unordered pair, so a program that stores edges as ordered tuples must either store each one once in a fixed order, as `edges` does with the smaller end first, or store both orders and halve the count. Mathlib makes that choice at the type level: an edge is `s(v, w)`, read "the unordered pair of v and w", of type `Sym2 V`, and `Sym2.eq_swap` says `s(v, w) = s(w, v)` (cards in `demos/GraphBasics.lean`).
:::

:::from-math
A textbook defines a graph as a pair (V, E) with E a set of 2-element subsets of V. Mathlib starts from the relation instead and derives the edge set from it, as a `Finset` of unordered pairs `s(v, w)` (type `Sym2 V`), so a symmetric, irreflexive relation and a set of 2-subsets carry the same information. The general double-counting lemma, for any relation between two finite sets, counts "the elements of `t` related to `a`" (`Finset.bipartiteAbove`) and "the elements of `s` related to `b`" (`Finset.bipartiteBelow`):

```lean src=math/chapters/34-combinatorics/demos/CountingLemmas.lean
/--
info: @Finset.sum_card_bipartiteAbove_eq_sum_card_bipartiteBelow : ∀ {α : Type u_1} {β : Type u_2} (r : α → β → Prop)
  {s : Finset α} {t : Finset β} [inst : (a : α) → (b : β) → Decidable (r a b)],
  ∑ a ∈ s, (Finset.bipartiteAbove r t a).card = ∑ b ∈ t, (Finset.bipartiteBelow r s b).card
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_card_bipartiteAbove_eq_sum_card_bipartiteBelow
```
:::

## IN YOUR EDITOR

Open `math/chapters/34-combinatorics/examples/RegularEdges.lean` and put the cursor at the end of the `simp only` line of `two_mul_card_edges_of_regular`. The Infoview shows `hs` after the rewriting:

:::state 34-combinatorics/examples/RegularEdges@r2 after

Delete `smul_eq_mul` from the list and look at `hs` again; then put it back. Run this lesson's checks from the repository root:

```sh
./prove check 34-04
```

Each exercise reports "starter state" until you fill its GAPs. The worked example itself checks clean:

:::expected 34-combinatorics/examples/RegularEdges

## PRACTICE

Every item may use Mathlib lemmas you find yourself.

**Warm-up** (`34-04-ex1`): no graph has degrees adding up to 7. `exact?` is off, because the lemma it needs is the one this lesson shows.

**Core** (`34-04-ex2`): bound the number of edges when no vertex has more than `d` neighbours, and show that a graph where every vertex has three neighbours has an even number of vertices; you state the helper it needs. `exact?` stays on, because finding the lemma that bounds a sum term by term is part of the work.

**Read the proof state** (`34-04-st`, off the clock): a teammate's attempt at a graph where every vertex has four neighbours is stuck. Read what the sum became, then finish the proof. `exact?` is off here too.

:::exercises

## EXPLAIN IT

Open `math/chapters/34-combinatorics/NOTES.md` (run `./prove notes 34` first if it does not exist yet) and answer the three prompts under 34-04, about the Core exercise `34-04-ex2`.

Compare your answers with "34-04 check your explanation" in `math/chapters/34-combinatorics/HINTS.md`.

## CARDS

```card
id: 34-04-a
q: Why is the sum of all the degrees of a finite simple graph twice its number of edges?
a: Both count the pairs (vertex, edge) where the vertex is an end of the edge. By vertices, each vertex gives its degree; by edges, each edge gives exactly two ends. The same finite set counted two ways has one size (`SimpleGraph.sum_degrees_eq_twice_card_edges`).
```

```card
id: 34-04-b
q: What do `[Fintype V]` and `[DecidableRel G.Adj]` provide in a statement about degrees, and which of them is a real hypothesis?
a: `[Fintype V]` says there are finitely many vertices, so the sum over every vertex exists and each neighbour set is finite. It is a real hypothesis: without it Lean cannot read the statement ("failed to synthesize" `Fintype V`). `[DecidableRel G.Adj]` is a procedure that decides adjacency, so Lean can list and count neighbours. It is bookkeeping, not a restriction: in a proof every relation can be given one, so asking for it loses no generality.
```
