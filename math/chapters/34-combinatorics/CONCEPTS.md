<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 34 · Combinatorics and finite sums

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the step-by-step proof states and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## The chapter on one card

Everything in this chapter is finite, so two routes are open: Lean can compute small cases, and a proof can count. The lessons do both, in that order: check a few values with `#eval` or `decide`, then prove the statement for every `n`. A check up to 30 is evidence; only the proof covers every `n`.

The chapter has seven moves. Each is one Mathlib fact (or one tactic) that changes the goal into something easier to prove.

| Move | The fact or tactic | What it does to the goal | Lesson |
|---|---|---|---|
| Count a finite set | `Finset.card_range`, `Finset.card_powerset` | a size becomes a number: `n`, or `2 ^ s.card` | 34-01 |
| Compare two sizes | `Finset.card_le_card` | `s.card ≤ t.card` becomes `s ⊆ t`, a stronger claim, which can be false | 34-01 |
| Peel off the last term | `Finset.sum_range_succ` | a sum over `Finset.range (n + 1)` becomes the sum over `Finset.range n` plus `f n`, so `ih` fits | 34-02 |
| Pigeonhole | `Finset.exists_ne_map_eq_of_card_lt_of_maps_to` | a collision becomes a size goal and a maps-to goal; you choose the holes | 34-03 |
| Count twice | `Finset.sum_comm`, `SimpleGraph.sum_degrees_eq_twice_card_edges` | a sum by rows becomes a sum by columns; a degree sum becomes twice the edges | 34-04 |
| Pascal's rule | `Nat.choose_succ_succ'` | an entry becomes the two entries above it | 34-05 |
| Small cases | `fin_cases`, then `decide` | a variable in a finite set becomes one closed goal per element | 34-05 |

Two facts come up again and again. `Finset.range n` is 0 to `n - 1`: it starts at 0 and stops before `n` (figure I3401). And `.card` lives on a `Finset`, not on a `Set`: when a lemma about `Finset` does not fit, look for the `↑` that turned your `Finset` into a `Set`.

## 34-01 · Finite sets and their sizes

**The idea.** Mathlib has two kinds of set. A `Set α` is a predicate, a membership test: it may hold for infinitely many elements, `#eval` cannot print it, and it has no `card`. A `Finset α` is finite data. `#print Finset` shows its two fields (`demos/FinsetIsData.lean`): `val`, a multiset (a finite list whose order does not count), and `nodup`, a proof that no element appears twice. So `{1, 1, 2}` and `{1, 2}` are the same `Finset`, `{3, 1, 2} = {1, 2, 3}` is proved by `decide`, and the size `s.card` ("the size of s") is computed (figure I140). `↑s`, "s as a set", turns a `Finset` into a `Set`; going back needs a proof that the set is finite.

Every size question in this chapter starts from `s.card`, `Finset.range n` and three lemmas. `Finset.range n` is the numbers 0, 1, …, n − 1: it starts at 0, stops before `n`, and has `n` elements (figure I3401). The lemmas (`demos/SizeLemmas.lean`, `demos/SetNotData.lean`):

- `Finset.card_range`: `(Finset.range n).card = n`;
- `Finset.card_le_card`: from `s ⊆ t`, `s.card ≤ t.card`, which turns a size comparison into a subset question;
- `Finset.card_powerset`: `s.powerset.card = 2 ^ s.card`, the number of subsets.

**For programmers.** A `Finset` is an immutable set value whose equality ignores order and repeats. `#eval` prints the list inside in the order it was built (`demos/PrintOrder.lean`), so two equal sets can print differently. The subsets of `Finset.range 4` are the four-bit flag masks (figure I3405).

**For mathematicians.** Mathlib says "finite" three ways: a `Finset α`, a `Set α` with a proof of `s.Finite`, and a type with `[Fintype α]`; bridge lemmas such as `Set.ncard_coe_finset` connect them (`demos/FiniteForms.lean`). `Set.ncard` measures a `Set` and gives the junk value 0 to an infinite one (`ncard_univ_nat` in `demos/SetNotData.lean`).

**Worked example** (`examples/RangeSubset.lean`): one size compared with another, without counting either.

```lean
theorem range_three_le : (Finset.range 3).card ≤ ({0, 1, 2, 7} : Finset ℕ).card := by
  apply Finset.card_le_card -- @at r1
  decide -- @at r2
```

After `apply`, the goal asks whether `Finset.range 3` is a subset of `{0, 1, 2, 7}`: a closed question about two finite sets, which `decide` settles. With `{1, 2, 3, 4}` on the right the same first line turns a true size comparison into a false subset claim, because 0 is missing; that is the read-the-state item.

**Real mistakes.**

- `.card` on a `Set` (`demos/SetHasNoCard.lean`). Lean looks for `Set.card` and finds nothing:

  ```text
  Invalid field `card`: The environment does not contain `Set.card`, so it is not possible to project the field `card` from an expression
  ```

  Write `Finset ℕ`, or use `Set.ncard` for a set that is really a `Set`.
- Expecting `rw` to finish a count. After `rw [Finset.card_powerset, Finset.card_range]` the goal compares a power of 2 with a numeral, and `rw` leaves it open (`demos/SizeLemmas.lean` pins the goal); `norm_num` evaluates it.
- Reading `Finset.range n` as 1 to `n`. `Finset.mem_range` says `m ∈ Finset.range n ↔ m < n`.

**Read more.** The Mathlib documentation of `Mathlib.Data.Finset.Basic` and `Mathlib.Data.Finset.Card`, and *Mathematics in Lean*, the chapter on discrete mathematics (finite sets and cardinalities).

## 34-02 · Big operators

**The idea.** `∑ i ∈ s, f i`, read "the sum over `i` in `s` of `f i`" and typed `\sum`, adds `f i` once for every element `i` of the finite set `s`; `∏`, typed `\prod`, multiplies them. `(Finset.range n).sum f` is the same sum in function form (`rfl` proves it), the form for text you write for the checker. Because a `Finset` is data, a sum over a concrete one is a number `#eval` prints. Over `Finset.range n` the terms are `f 0` up to `f (n - 1)`, never `f n`. The body of a `∑` takes in `*` and `^` but stops before `+` and `-`, so `∑ i ∈ s, f i + 1` adds 1 once; brackets put it inside.

**The empty sum and product.** Over no terms, the sum is 0 and the product is 1: the values that change nothing under `+` and `*`, which keep the next fact true at `n = 0`.

**The one structural fact.** `Finset.sum_range_succ`: the sum over `Finset.range (n + 1)` is the sum over `Finset.range n` plus the last term `f n` (`Finset.prod_range_succ` for products). It is the recursion behind every induction on such a sum: in the step, `ih` is about the sum up to `k`, and peeling the last term off the goal's sum makes `ih`'s sum appear. `Finset.sum_range_succ'` splits off the first term instead, which leaves a shifted sum that `ih` does not mention; it is the right tool when the first term is the special one, as at the edge of a row of Pascal's triangle. `exact?` finds a lemma for the goal as it stands, as it finds `Finset.sum_add_distrib` for a sum of sums.

**For programmers.** `∑` is a fold over a collection without order, which is why its lemmas ask for a commutative addition (`AddCommMonoid`). A loop's accumulator, written as recursion, equals the sum by an induction whose step is `Finset.sum_range_succ` (`examples/RunningTotal.lean`).

**For mathematicians.** It is Σ_{i∈s} with the index set named. Reversing (`Finset.sum_range_reflect`) and telescoping (`Finset.sum_range_sub`, in `ℤ`, not `ℕ`) work as on paper.

**Worked example** (`examples/TelescopePowers.lean`): the differences of neighbouring powers of 2 collapse to the last power minus the first.

```lean src=math/chapters/34-combinatorics/examples/TelescopePowers.lean
theorem telescope_pow (n : ℕ) :
    ∑ i ∈ Finset.range n, ((2 : ℤ) ^ (i + 1) - 2 ^ i) = 2 ^ n - 1 := by
  have h := Finset.sum_range_sub (fun i => (2 : ℤ) ^ i) n -- @at p1
  rw [h, pow_zero] -- @at p2
```

**The real mistakes.**

- Using `ih` before peeling. `rw [ih]` needs `ih`'s sum in the goal, and the goal's sum runs one number further (`demos/IhTooEarlyAttempt.lean`, `generated/out/34-combinatorics/demos/IhTooEarlyAttempt.txt`):

```text
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  ∑ i ∈ Finset.range (k + 1), (2 * i + 2)
in the target expression
  ∑ i ∈ Finset.range (k + 1 + 1), (2 * i + 2) = (k + 1 + 1) * (k + 1 + 2)
```

- Finishing a nonlinear step with `omega`. After the peel and `ih`, the Gauss step is a polynomial identity; `omega` treats each product of unknowns as an atom and reports a possible counterexample (`demos/GaussOmega.lean`). `ring` proves it.
- Reading `Finset.range n` as 1 to n, or the empty product as 0: check small cases with `#eval` first (`demos/RangeStopsBefore.lean`).

**Read more.** Mathlib's documentation of `Mathlib.Algebra.BigOperators.Group.Finset.Basic` and of `Finset.sum_range_succ`; *Mathematics in Lean*, the section on induction with finite sums in its chapter on discrete mathematics.

## 34-03 · Pigeonhole

**The idea.** If more pigeons than holes each fly into a hole, two different pigeons share a hole. Mathlib's form is `Finset.exists_ne_map_eq_of_card_lt_of_maps_to`: the pigeons are a finite set `s`, the holes a finite set `t`, and a function `f` says where each pigeon goes. It asks for two facts, `t.card < s.card` (fewer holes than pigeons) and `Set.MapsTo f ↑s ↑t` (read "`f` maps `s` into `t`": every pigeon lands in a hole of `t`), and it concludes `∃ x ∈ s, ∃ y ∈ s, x ≠ y ∧ f x = f y`. It never says which two pigeons.

**Applying it.** `apply` reads `s` and `f` off the goal. The holes `t` are not in the conclusion; you name them, `(t := Finset.range 4)`, and the wrong holes make the size goal false. The name reads conclusion first, then `_of_` and the hypotheses.

**The other face.** `Finset.card_le_card_of_injOn`: a map injective on `s` (`Set.InjOn f ↑s`) from `s` into `t` shows `s.card ≤ t.card`. Pigeonhole is its contrapositive.

**Without loss of generality.** `wlog hxy : x < y generalizing x y with H` leaves two goals: the reduction goal, with `hxy : ¬x < y` and `H`, the main case for every `x` and `y`; then the main case. Nothing is dropped: `H` at `y` and `x`, swapped, closes the reduction goal. For two short mirror cases a `by_cases` split is as short; `wlog` pays off when the main case is long.

**For programmers.** Five keys in four hash buckets always collide (`examples/HashBuckets.lean`): certainty, not the birthday problem's likelihood.

**For mathematicians.** The work is in the side goals: the `↑` in `Set.MapsTo f ↑s ↑t` is a real coercion, and `Finset` membership lemmas fit only after `Finset.mem_coe`. Integer pigeons need `Int.toNat` to land in `Finset.range n`, with `Int.emod_nonneg` and `Int.emod_lt_of_pos` for `omega` (`examples/IntRemainders.lean`); `Int.emod_eq_of_lt` says a number from 0 up to the divisor is its own remainder, and `Finset.mem_image` reads membership in `s.image g`. Interval lemmas live under the number type: `Nat.card_Icc`, not `Finset.card_Icc`. Mathlib also has `Fintype.exists_ne_map_eq_of_card_lt` and a generalized pigeonhole (`demos/PigeonholeVariants.lean`).

**Worked example** (`examples/OrderedCollision.lean`): a collision at two different positions can be named in order.

```lean src=math/chapters/34-combinatorics/examples/OrderedCollision.lean
theorem ordered_collision (f : ℕ → ℕ) (x y : ℕ) (hne : x ≠ y) (h : f x = f y) :
    ∃ i j, i < j ∧ f i = f j := by
  wlog hxy : x < y generalizing x y with H -- @at w1
  · exact H y x (Ne.symm hne) h.symm (by omega) -- @at w2
  · exact ⟨x, y, hxy, h⟩ -- @at w3
```

**The real mistakes.**

- Rewriting a coerced membership with a `Finset` lemma. After `intro i hi` the maps-to goal is about the set `↑(Finset.range 4)`, so `rw [Finset.mem_range]` fails (`demos/MapsToCoercion.lean`, `generated/out/34-combinatorics/demos/MapsToCoercion.txt`):

```text
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  ?m.1 ∈ Finset.range ?m.2
in the target expression
  (fun x => a x % 4) i ∈ ↑(Finset.range 4)
```

  The fix is `rw [Finset.mem_coe, Finset.mem_range]`, or `simp only [Finset.coe_range, Set.mem_Iio]`, which also beta-reduces the application.
- Choosing one hole per pigeon. With `(t := Finset.range 5)` for five numbers, the size goal says a number is less than itself (`demos/WrongHolesAttempt.lean`).
- Reading the maps-to condition as the count, or the conclusion as "two equal pigeons".

**Read more.** Mathlib's documentation of the lemma and of `wlog`; *Mathematics in Lean*, its chapter on discrete mathematics; M. Aigner and G. M. Ziegler, *Proofs from THE BOOK*, the chapter "Pigeon-hole and double counting".

## 34-04 · Double counting

**The idea.** Count one finite collection in two ways and you get the same number. Arrange the collection as marks in a grid, rows indexed by a finite set `s` and columns by a finite set `t`, a mark where `r i j` holds. Adding row totals and adding column totals both count every mark once. In Lean a mark is `if r i j then 1 else 0`, and the two orders of adding are equal by `Finset.sum_comm`. `Finset.card_filter` turns a count, the size of a filtered set, into such a sum of ones and zeros, and `Finset.card_eq_sum_ones` turns any size into a sum of ones. `examples/PairsTwoWays.lean` (the lesson's lab) uses all three to count the pairs (element, subset) both ways for every `n`. The subsets of `Finset.range 4` give a check by `#eval`: adding the subsets' sizes and counting, for each element, the subsets that contain it print the same number (`demos/SubsetIncidences.lean`).

**Graphs.** A simple graph in Mathlib is `SimpleGraph V`: a relation `G.Adj` on the vertices that is symmetric and irreflexive (no loops). An edge is an unordered pair `s(v, w)` of type `Sym2 V`. `G.degree v` counts the neighbours of `v`, and `G.edgeFinset` is the finite set of edges. Both need instance arguments: `[Fintype V]`, a real hypothesis (finitely many vertices, so `∑ v, G.degree v`, the sum over `Finset.univ`, exists), and `[DecidableRel G.Adj]`, bookkeeping that lets Lean decide adjacency (classically every relation has it, `Classical.decRel`).

**The handshake lemma.** In the vertex–edge grid every column has exactly two marks, the edge's two ends, so `SimpleGraph.sum_degrees_eq_twice_card_edges`: `∑ v, G.degree v = 2 * G.edgeFinset.card`. The rest is corollaries: the degree sum is even (`even_two_mul`), and in a graph where every vertex has `d` neighbours, `Finset.sum_const`, `Finset.card_univ` and `smul_eq_mul` turn the sum into `Fintype.card V * d`. `n • b` (scalar multiplication) is `b` added `n` times. `Finset.sum_nat_mod` takes a sum mod `n` term by term, which settles parity questions.

**For programmers.** An adjacency list stores every edge twice, once under each end, so the total length of the neighbour lists is twice the number of edges (`examples/AdjacencyList.lean`). The theorem says this for every finite graph; an evaluation checks one.

**For mathematicians.** A graph is usually a pair (V, E) with E a set of 2-element subsets; Mathlib starts from the relation and derives the edges. The general double-counting lemma for a relation between two finite sets is `Finset.sum_card_bipartiteAbove_eq_sum_card_bipartiteBelow`.

**Worked example** (`examples/GridCount.lean`): the two orders of adding a grid of ones and zeros.

```lean src=math/chapters/34-combinatorics/examples/GridCount.lean
theorem rows_eq_columns (s t : Finset ℕ) (r : ℕ → ℕ → Prop) [DecidableRel r] :
    ∑ i ∈ s, ∑ j ∈ t, (if r i j then 1 else 0) =
      ∑ j ∈ t, ∑ i ∈ s, (if r i j then 1 else 0) := by
  rw [Finset.sum_comm] -- @at c1
```

**The real mistakes.**

- Stating a fact about degrees for a graph on any type. Lean cannot read the statement (`demos/HandshakeNeedsFintype.lean`, `generated/out/34-combinatorics/demos/HandshakeNeedsFintype.txt`):

```text
error: failed to synthesize instance of type class
  Fintype ↑(G.neighborSet v)
```

- Stopping the rewriting early. After `simp only [h, Finset.sum_const] at hs`, `hs` still holds `Finset.univ.card • 4`, which `omega` cannot link to `Fintype.card V` (`demos/FourRegularAttempt.lean`); add `Finset.card_univ` and `smul_eq_mul`.
- Believing the number of handshakes is even. It can be odd; the sum of everyone's handshake counts is the even one.

**Read more.** Mathlib's documentation of `Mathlib.Combinatorics.SimpleGraph.DegreeSum`; *Mathematics in Lean*, the chapter on discrete mathematics; M. Aigner and G. M. Ziegler, *Proofs from THE BOOK*, the chapter on pigeonhole and double counting.

## 34-05 · Binomial coefficients

**The idea.** `n.choose k`, read "n choose k", is the number of k-element subsets of a set with `n` elements. A subset has no order, so {0, 1} and {1, 0} count once; ordered selections are `k!` times as many. Mathlib defines `Nat.choose` by recursion, with three rows: `n.choose 0` is 1, `Nat.choose 0 (k + 1)` is 0, and Pascal's rule. `Finset.card_powersetCard` proves that this recursion counts subsets: the k-subsets of `s`, `Finset.powersetCard k s`, number `s.card.choose k`.

**Pascal's rule.** `Nat.choose_succ_succ'`: `(n + 1).choose (k + 1) = n.choose k + n.choose (k + 1)`. Split the (k + 1)-subsets of {0, …, n} by whether they contain n: those that do pick k more from {0, …, n − 1}, those that do not pick all k + 1 from there. Every induction on a row or a column of the triangle uses it in its step. The edges are `Nat.choose_zero_right` and `Nat.choose_self`; symmetry, `Nat.choose_symm`, needs `k ≤ n`, because past the edge `n.choose k` is 0 while `n - k` stops at 0.

**Small cases.** `decide` closes a statement only if it is closed (no free variable), has a `Decidable` instance, and evaluates within Lean's limits. `fin_cases hk` turns `hk : k ∈ s`, for an explicit finite `s`, into one goal per element with `k` replaced; `decide`, `simp only` and `ring` then work on each goal. For a bound `k < 3`, `interval_cases k` does the same job and keeps `k` and the bound in the context.

**For programmers.** Counting the masks with two bits set is a popcount filter over every mask; computing `n.choose k` is a table filled row by row with Pascal's rule. The table is the definition; the filter is what `Finset.card_powersetCard` says it equals.

**For mathematicians.** These are the identities you know, proved by the inductions you know. The general binomial theorem is `add_pow`, over any commutative semiring, with a cast on its coefficient. Mathlib's own column sum `Nat.sum_Icc_choose` runs over `Finset.Icc k n`; the range form starts at row 0, where the extra terms are 0.

**Worked example** (`examples/SecondColumn.lean`): the Gauss sum as an entry of column 2.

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

**The real mistakes.**

- `decide` on a statement with a variable (`demos/DecideFreeVariable.lean`, `generated/out/34-combinatorics/demos/DecideFreeVariable.txt`):

```text
error: Expected type must not contain free variables
  n.choose 1 = n
```

  The statement is true for every `n`; it needs a proof (`Nat.choose_one_right`), not an evaluation.
- `decide` on a big closed count, such as the subsets of `Finset.range 10`: its unfolding passes Lean's default recursion limit (`demos/DecideLimits.lean`). Rewrite with `Finset.card_powerset` and `Finset.card_range`, then `norm_num`.
- Expecting `fin_cases` to leave one goal, or forgetting that `Finset.range 4` stops before 4: the goals are the elements, «0» to «3».
- Applying `Nat.choose_symm` without its hypothesis `k ≤ n`.

**Read more.** Mathlib's documentation of `Mathlib.Data.Nat.Choose.Basic` (the definition and Pascal's rule) and `Mathlib.Data.Nat.Choose.Sum` (row sums, the hockey stick and `add_pow`); *Mathematics in Lean*, its chapter on discrete mathematics.
