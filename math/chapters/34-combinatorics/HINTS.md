<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 34 · Combinatorics and finite sums

Four hints for every exercise, the review, both AI items and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the counting move the goal needs (count a finite set, peel off the last term, pigeonhole, count twice, Pascal's rule) and the tactic or kind of lemma that makes it.
- **Hint 3** gives the first line or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

## 34-01 · Finite sets and their sizes

### 34-01-ex1 hint 1
`card_subsets_range_twelve`: how many subsets does the finite set {0, 1, …, 11} have? `evens_le_range`: the set {0, 2, 4} has at most as many elements as {0, 1, 2, 3, 4}; show it without counting either set.

### 34-01-ex1 hint 2
Both are size statements, and each matches the conclusion of one size lemma from lesson 34-01. The first is about the size of a powerset (`Finset.card_powerset`, then `Finset.card_range`); after the rewrites only arithmetic on numerals is left, and `rw` does not evaluate it, so finish with the tactic from 31-03 that does. The second compares two sizes: `Finset.card_le_card` turns it into a subset question, which is closed and finite, so a decider settles it.

### 34-01-ex1 hint 3
The first proof is `rw [Finset.card_powerset, Finset.card_range]`, then `norm_num`. The second starts `apply Finset.card_le_card`.

### 34-01-ex1 hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/01-ex1-count-the-subsets/SubsetCounts.lean`. Compare the first proof with `card_subsets_range_four` in `examples/SixteenSubsets.lean`, and the second with `range_three_le` in `examples/RangeSubset.lean`.

### 34-01-ex2 hint 1
`CoversBelow s n` says: each of the numbers 0, 1, …, n − 1 is in `s`. It says nothing about numbers from `n` on, so `withFive`, which also holds 5, covers below 3, and so does `Finset.range (n + k)`, which holds `n` itself when `k ≥ 1`. The `kills` theorems say it is false for a set that starts at 1, for a set that stops too early, and for `Finset.range n` asked to cover below `n + 1`. To say "not in", write `x ∉ s` (typed `\notin`), the same statement as `¬ (x ∈ s)`.

### 34-01-ex2 hint 2
"Every number below `n`" is exactly `Finset.range n` (figure I3401 in 34-01), so the definition can be one subset statement. For the concrete theorems, unfold your definition and let `decide` check the finite question. The family theorems hold for every `n`, so they need a proof: `holds_family` asks whether a set is a subset of itself; `holds_super` asks whether every number below `n` is below `n + k` (take a number, turn both memberships into inequalities with `Finset.mem_range`, and compare); `kills_family` and `necessary` are size comparisons with `Finset.card_le_card` and `Finset.card_range`.

### 34-01-ex2 hint 3
The definition is `Finset.range n ⊆ s`. `holds_ref` is `unfold CoversBelow` then `decide`. `holds_super` is `unfold CoversBelow`, `intro x hx`, `rw [Finset.mem_range] at hx ⊢`, `omega`. `kills_family` starts `unfold CoversBelow`, `intro h`, `have hle := Finset.card_le_card h`; rewrite both sizes with `Finset.card_range` and `omega` sees `n + 1 ≤ n`.

### 34-01-ex2 hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/01-ex2-covers-below/BelowCover.lean`. If `decide` reports that a proposition about your definition is false, your definition rejects a set it should accept, or accepts one it should reject: read the proposition it prints.

### 34-01-st hint 1
The teammate's statement compares two numbers, the size of `Finset.range 4` and the size of `{1, 2, 3, 4}`. Each step of the attempt changes the goal; find the first goal that is false.

### 34-01-st hint 2
`Finset.card_le_card` trades a size comparison for a subset statement, which is a stronger claim: two sets can have comparable sizes without one sitting inside the other. Read the goal after each line and ask whether it is still true. Which numbers are in `Finset.range 4` (figure I3401 in 34-01)?

### 34-01-st hint 3
The goal became false after `apply Finset.card_le_card`: `Finset.range 4` contains 0, and `{1, 2, 3, 4}` does not. The statement itself is true. Your proof starts `rw [Finset.card_range]`, so the left side becomes a number.

### 34-01-st hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/01-st-the-wrong-subset/RangeFourLe.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 34-01 check your explanation
**A good answer, for 34-01-ex2 (covers below):**

- *What I proved, and why the statement says what I meant:* "`CoversBelow s n` is `Finset.range n ⊆ s`, and `Finset.range n` is the numbers 0 to n − 1, so it says that every number below `n` is in `s`. The locked theorems show that it accepts `withFive` and every `Finset.range n`, rejects a set without 0 and a set without 2, and rejects `Finset.range n` as a cover of `n + 1`, which catches the from-one and the up-to-and-including readings. `necessary` adds that such a set has at least `n` elements."
- *Which hypothesis or definition, if changed, breaks it:* "Writing `Finset.range (n + 1)` makes `holds_ref` false; reading the numbers as 1 to `n` makes `kills_m1` false. In `necessary`, without the hypothesis there is no subset to compare, and `n ≤ s.card` fails for small sets."
- *What this proof does not establish:* "It says nothing about numbers at or above `n`, nor about `Set`s. The kills test only the wrong sets the file names; another wrong definition might pass them, so I still read my definition against its sentence."

**A weak answer:** "I unfolded the definition and used decide, and the card lemma for the rest."

**Why it is weak:** it names tactics, not the claim; it does not say which misreadings the kills rule out, and it says nothing about what the definition leaves open.

## 34-02 · Big operators

### 34-02-ex1 hint 1
Add the powers of 2 below `2 ^ n`, then add 1 once: the result is `2 ^ n`. For `n = 3`: `1 + 2 + 4`, plus 1, is 8. The `+ 1` is outside the sum.

### 34-02-ex1 hint 2
Peel off the last term. Induct on `n`; the zero case is a computation (the empty sum is 0). In the step, `Finset.sum_range_succ` splits `2 ^ k` off the sum, so that `ih`'s sum appears in the goal. What is left is linear in "the sum" and the powers of 2, and the tactic of 07-05 reads `ih` from the context. If you want `2 ^ (k + 1)` written as `2 ^ k * 2` first, rewrite with `pow_succ`, or state it in a `have`.

### 34-02-ex1 hint 3
The step is `rw [Finset.sum_range_succ]`, then `omega`, which reads `ih` from the context. (`rw [Finset.sum_range_succ, pow_succ]` first writes `2 ^ (k + 1)` as `2 ^ k * 2`; `omega` does not need it.)

### 34-02-ex1 hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/02-ex1-powers-of-two/PowersOfTwo.lean`.

### 34-02-ex2 hint 1
`SumsTo f g` should say: for every `n`, adding `f 0`, `f 1`, …, `f (n - 1)` gives `g n`. That is `n` terms, so at `n = 0` there are none and `g 0` must be 0.

### 34-02-ex2 hint 2
Use `Finset.range n`, not `Finset.range (n + 1)`: the sum must stop before `n`. In the theorems, peel off the last term with `Finset.sum_range_succ` (`holds_ref`, `step`), use the empty sum `Finset.sum_range_zero` (`at_zero`), and count `n` copies of a constant with `Finset.sum_const` and `Finset.card_range` (`holds_const`). To reject a pair, assume `h : SumsTo f g` and look at `h 0` or `h 1`.

### 34-02-ex2 hint 3
The statement is `∀ n, (Finset.range n).sum f = g n`. `at_zero` starts `rw [← h 0]`; `step` starts `rw [← h (n + 1), ← h n]`. In `holds_ref`, after `rw [Finset.sum_range_succ, ih]` and `unfold pairsTotal doubled`, split `k` with `cases k`, because `k + 1 - 1` is a `ℕ` subtraction.

### 34-02-ex2 hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/02-ex2-sums-to/RunningSums.lean`; the model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 34-02-ex3 hint 1
The sum of the cubes `0 ^ 3` to `n ^ 3` equals the square of `0 + 1 + … + n`, for every `n`.

### 34-02-ex3 hint 2
Peel off the last term on both sides, then use `ih`: `Finset.sum_range_succ` on the cubes, and on the plain sum inside the square; to rewrite only the plain sum, give the lemma its function and its number, `Finset.sum_range_succ (fun i => i) (k + 1)`. Write `S` for the sum up to `k`. The goal is then `S ^ 2 + (k + 1) ^ 3 = (S + (k + 1)) ^ 2`; multiplied out, it holds exactly when `2 * S * (k + 1) + (k + 1) ^ 2 = (k + 1) ^ 3`, that is, when `2 * S = k * (k + 1)`. That is the Gauss sum: state it as a helper lemma and prove it the way `examples/GaussSum.lean` does, or find it in Mathlib. In the step, the goal is not linear (it squares the sum), so `omega` cannot finish it, and neither can `ring` alone, because the helper is an equation `ring` does not read; `nlinarith` (31-04) multiplies hypotheses together before it adds them up, so give it your helper in brackets.

### 34-02-ex3 hint 3
The helper is `theorem two_mul_sum (n : ℕ) : 2 * (Finset.range (n + 1)).sum (fun i => i) = n * (n + 1)` (write the sum in this function form; it is the same sum as `∑ i ∈ Finset.range (n + 1), i`). In the step of `sum_cubes`: `have h := two_mul_sum k`, then `rw [Finset.sum_range_succ, ih, Finset.sum_range_succ (fun i => i) (k + 1)]`, then `nlinarith [h]`.

### 34-02-ex3 hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/02-ex3-cubes-and-squares/Nicomachus.lean`.

### 34-02-st hint 1
The teammate's step case asks for the sum over `Finset.range (k + 1 + 1)`, and its first line, `rw [ih]`, was refused. Which line failed, and what has to happen to the goal before it can work?

### 34-02-st hint 2
`rw [ih]` looks for `ih`'s left side, the sum over `Finset.range (k + 1)`, in the goal. The goal's sum runs one number further. The lemma that splits the last term off a sum over `Finset.range (n + 1)` makes `ih`'s sum appear.

### 34-02-st hint 3
The failing line is `rw [ih]`, and the lemma is `Finset.sum_range_succ`. The step is `rw [Finset.sum_range_succ, ih]`, then `ring`.

### 34-02-st hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/02-st-peel-before-ih/PeelFirst.lean`, with `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 34-02 check your explanation
**A good answer, for 34-02-ex2 (sums to):**

- *What I proved, and why the statement says what I meant:* "`SumsTo f g` says that for every `n`, the sum of `f` over `Finset.range n` is `g n`: the total of the first `n` values, `f 0` to `f (n - 1)`. It accepts the doubled numbers with `n * (n - 1)` and every constant with `n * c`, and it rejects a total that runs one term too far."
- *Which hypothesis or definition, if changed, breaks it:* "With `Finset.range (n + 1)` the total would include `f n`, and `at_zero` would fail: `g 0` would be `f 0`, not the empty sum 0. With only the step rule `g (n + 1) = g n + f n`, nothing fixes where the total starts, so `kills_family` cannot be proved."
- *What this proof does not establish:* "Anything about a real loop's code or about overflow; it is about natural numbers and Mathlib's sum."

**A weak answer:** "I defined SumsTo with a sum and proved everything by induction and simp."

**Why it is weak:** it names tactics, not the claim. It never says which terms the sum adds, why the range stops before `n`, or what the theorems rule out.

## 34-03 · Pigeonhole

### 34-03-ex1 hint 1
Thirteen people and only twelve months: two different people were born in the same month. Which finite set are the pigeons, which are the holes, and which function sends a person to a hole? The months run from 1 to 12, not from 0.

### 34-03-ex1 hint 2
Pigeonhole: `apply` the lemma of the chapter hook and give it the holes with a named argument. The holes are the months 1 to 12, `Finset.Icc 1 12`; `Finset.range 12` would be 0 to 11 and would miss month 12. `apply` leaves two goals. The size goal compares the size of the months with the size of `Finset.range 13`: rewrite each size with its lemma, then compare two numbers with `norm_num`. The maps-to goal asks that every person's month is a hole: after `intro`, the membership is in a set, `↑(…)`, so turn it back into a `Finset` membership, then into the two inequalities that `hm` gives.

### 34-03-ex1 hint 3
The first line is `apply Finset.exists_ne_map_eq_of_card_lt_of_maps_to (t := Finset.Icc 1 12)`. Size goal: `rw [Nat.card_Icc, Finset.card_range]`, then `norm_num`. Maps-to goal: `intro p _`, then `rw [Finset.mem_coe, Finset.mem_Icc]`, then `hm` at `p`.

### 34-03-ex1 hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/03-ex1-thirteen-people/BirthMonths.lean`; the model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 34-03-ex2 hint 1
`Collides f s` should say: there are two elements of `s`, not the same element twice, that `f` sends to the same place. Then `holds_ref` is true (0 and 3 both have remainder 0 mod 3), and nothing collides on a one-element set or under doubling.

### 34-03-ex2 hint 2
Write it with two "there is … in `s`" and a conjunction of `≠` and `=`. To accept a case, name the pair, or let `decide` check a finite one. To reject a case, assume a collision, open it with `obtain`, and find the clash with `omega`. `holds_family` is pigeonhole itself, and `ordered` needs `wlog` with a `generalizing` clause, so that the main case can be used with the two elements swapped.

### 34-03-ex2 hint 3
The statement is `∃ x ∈ s, ∃ y ∈ s, x ≠ y ∧ f x = f y`. `kills_single`: after `obtain ⟨x, hx, y, hy, hne, _⟩ := h`, `rw [Finset.mem_singleton] at hx hy`, then `omega`. `kills_inj`: `simp only at hxy` first, so `omega` sees `2 * x = 2 * y`. `holds_family`: `unfold Collides`, then `exact Finset.exists_ne_map_eq_of_card_lt_of_maps_to hc hm`. `ordered`: open `h`, then `wlog hlt : x < y generalizing x y with H`; the reduction goal is `H y hy x hx` applied to `Ne.symm hne`, `hxy.symm` and `(by omega)`.

### 34-03-ex2 hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/03-ex2-define-a-collision/Collisions.lean`; the model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 34-03-st hint 1
The teammate's size goal is `(Finset.range 5).card < (Finset.range 5).card` right after the `apply` line. Is that true? Which line put it there?

### 34-03-st hint 2
The size goal is decided by the holes you choose, so it is decided on the `apply` line. The rewrite after it changes how the goal looks, not whether it is true. For the holes, ask where the map `fun x => a x % 4` can send a number: how many remainders mod 4 are there?

### 34-03-st hint 3
The line is the `apply` line with `(t := Finset.range 5)`, and the right holes are `Finset.range 4`, four of them. For `two_share_mod_six`, apply the lemma with `(t := Finset.range 6)`; close the size goal with `rw [Finset.card_range, Finset.card_range]` and `norm_num`, and the maps-to goal with `intro i _`, `simp only [Finset.coe_range, Set.mem_Iio]` and `omega`.

### 34-03-st hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/03-st-the-wrong-holes/SevenNumbers.lean`, with `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 34-03 check your explanation
**A good answer, for 34-03-ex2 (define a collision):**

- *What I proved, and why the statement says what I meant:* "`Collides f s` says there are `x` and `y` in `s` with `x ≠ y` and `f x = f y`: two different elements, one image. It holds for remainders mod 3 on `Finset.range 4` and, by pigeonhole, for every map from a bigger finite set into a smaller one; it fails on a one-element set and for doubling. Every collision can be named in order, the smaller element first."
- *Which hypothesis or definition, if changed, breaks it:* "Without `x ≠ y`, every element collides with itself, and `kills_single` cannot be proved. In `holds_family`, without `t.card < s.card` the map could be injective, as doubling is, and there would be no collision. In `ordered`, `wlog` without `generalizing` states the main case for `f` and `s` too, so the call to `H` needs them as arguments."
- *What this proof does not establish:* "How many collisions there are, which elements collide, or how to find them; and nothing about sets that are not finite."

**A weak answer:** "I defined Collides and used pigeonhole and wlog to prove the theorems."

**Why it is weak:** it names tools, not the claim. It never says why `x ≠ y` is in the statement, what each `kills_` theorem rules out, or what the theorems leave unsaid.

## 34-04 · Double counting

### 34-04-ex1 hint 1
The degrees of any finite simple graph cannot add up to 7. Show that the sum of the degrees is always twice some natural number, and that twice a natural number is never 7.

### 34-04-ex1 hint 2
The move is "count twice": the handshake lemma says the sum of the degrees is twice the number of edges. Rewrite the goal with it, then the goal is linear arithmetic about one atom, which `omega` decides.

### 34-04-ex1 hint 3
The first line is `rw [G.sum_degrees_eq_twice_card_edges]`.

### 34-04-ex1 hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/04-ex1-no-seven/DegreeParity.lean`.

### 34-04-ex2 hint 1
Three statements, all about the sum of the degrees. Your helper: in a graph where every vertex has degree `d`, twice the number of edges is the number of vertices times `d`. `two_mul_card_edges_le`: if every degree is at most `d`, twice the number of edges is at most that. `card_even_of_cubic`: if every degree is 3, the number of vertices is even. Each one starts from the handshake lemma of lesson 34-04.

### 34-04-ex2 hint 2
The helper rewrites the sum of the degrees until it is `Fintype.card V * d`, as `examples/RegularEdges.lean` does. The bound: rewrite the goal backwards with the handshake lemma (`rw [← …]`), so that the sum of the degrees appears on the left. Then bound that sum term by term: each degree is at most `d`, so the sum is at most the sum of `d` over every vertex, and Mathlib has a lemma that adds up inequalities term by term. To let `exact?` find it, make the right side a sum too: `rw [← smul_eq_mul, ← Finset.card_univ, ← Finset.sum_const]`. Backwards rewrites go outside-in: the first turns the product `Fintype.card V * d` into `Fintype.card V • d`, the second turns `Fintype.card V` into the size of `Finset.univ`, and only then does the third find `Finset.univ.card • d` and make it the sum of `d` over every vertex (in the other order, `rw` finds nothing to rewrite). Now `exact?` prints the line that closes the goal; replace `exact?` by that line. The cubic count applies your helper at `d = 3`, turns `Even` into a remainder (`Nat.even_iff`), and finishes with linear arithmetic.

### 34-04-ex2 hint 3
The helper's proof starts `have hs := G.sum_degrees_eq_twice_card_edges`, then rewrites `hs` as `examples/RegularEdges.lean` does. The bound starts `rw [← G.sum_degrees_eq_twice_card_edges]`; its key lemma is `Finset.sum_le_sum`. Instead of the backwards rewrites you can pass its arguments by name, `have hle := Finset.sum_le_sum (s := Finset.univ) (g := fun _ => d) (fun v _ => h v)`, so that Lean writes both sums for you, and then rewrite `hle` with `Finset.sum_const`, `Finset.card_univ` and `smul_eq_mul`. The cubic count starts with your helper at `3`, then `rw [Nat.even_iff]`.

### 34-04-ex2 hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/04-ex2-bounded-degrees/DegreeBounds.lean`.

### 34-04-st hint 1
In a graph where every vertex has four neighbours, show that there are twice as many edges as vertices. For `ANSWERS.toml`, read `hs` in the state right before the teammate's `omega` line, and name the two lemmas that would finish the rewriting.

### 34-04-st hint 2
`omega` reads linear arithmetic over natural numbers and treats everything else as an unknown. Compare the atoms in its message with `hs`: is any atom of the goal mentioned on the left side of `hs`? The size of `Finset.univ` and `•` are what stand between `hs` and the goal.

### 34-04-st hint 3
`demos/DoubleCountingCards.lean` has the card that turns the size of `Finset.univ` into `Fintype.card`, and `demos/CountingLemmas.lean` the one that turns `•` into `*`. Add both to the teammate's `simp only` list.

### 34-04-st hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/04-st-what-the-sum-became/FourRegular.lean`, and the protected answers are in `ANSWERS.toml` beside it. The model explanation is `EXPLAIN.md` in the same folder.

### 34-04 check your explanation
**A good answer, for 34-04-ex2 (bounded degrees):**

- *What I proved, and why the statement says what I meant:* "In a finite simple graph where every vertex has at most `d` neighbours, twice the number of edges is at most the number of vertices times `d`; and if every vertex has exactly three neighbours, the number of vertices is even. Both come from counting the pairs (vertex, edge) where the vertex is an end of the edge in two ways, which is the handshake lemma."
- *Which hypothesis or definition, if changed, breaks it:* "Dropping `h` from the cubic count breaks it: a triangle has three vertices, each of degree 2. Replacing `3` by `4` keeps the proof running but proves nothing about parity, since `Fintype.card V * 4` is even for any number of vertices. Without `[Fintype V]` the statements do not elaborate."
- *What this proof does not establish:* "Anything about multigraphs or loops, or about infinite graphs. The bound does not say that a graph with that many edges exists. The proofs trust Mathlib's handshake lemma."

**A weak answer:** "It proves the degree bounds with simp and omega."

**Why it is weak:** it names tactics instead of the claim, gives no reason why the sum of degrees is twice the number of edges, and says nothing about which hypothesis matters or what the theorems leave out.

## 34-05 · Binomial coefficients

### 34-05-ex1 hint 1
Row 3 of Pascal's triangle reads the same from both ends: for each `k` from 0 to 3, the entry in place `k` equals the entry in place `3 - k`. Each single case is a computation on numerals; the variable `k` is what stops `decide`.

### 34-05-ex1 hint 2
Split the hypothesis `hk : k ∈ Finset.range 4` into one goal per value of `k`, with the tactic of this lesson. After the split no variable is left, so the decider from chapter 10 can close each goal. One line can run a tactic on every open goal.

### 34-05-ex1 hint 3
`fin_cases hk`, then `all_goals decide`.

### 34-05-ex1 hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/05-ex1-small-rows/SmallRows.lean`.

### 34-05-ex2 hint 1
Add column `k` of the triangle from row 0 down to row `n`: `Nat.choose 0 k + Nat.choose 1 k + … + n.choose k`. The claim is that the total is `(n + 1).choose (k + 1)`, the entry one row lower and one column to the right. For `k = 1` it is the pairs column of the lesson, so the proof has the same shape: an induction on `n` whose step peels off the last term and uses Pascal's rule.

### 34-05-ex2 hint 2
Induct on `n`, as in `examples/SecondColumn.lean`; the sum runs from row 0, and the rows above `k` add 0 (`Nat.choose_eq_zero_of_lt`), so nothing special happens there. Zero case: a sum over `Finset.range 1` has one term (`Finset.sum_range_one`); on the right, Pascal's rule splits `(0 + 1).choose (k + 1)`, and `Nat.choose_zero_succ` says a set with no elements has no subsets of size `k + 1`. Step: peel off the last term with `Finset.sum_range_succ`, use `ih`, then apply Pascal's rule to the right side, `(m + 1 + 1).choose (k + 1)`, at the row and column that make the peeled-off term appear (which of the two entries of the row above is it?), and finish the algebra.

### 34-05-ex2 hint 3
Zero case: `rw [Finset.sum_range_one, Nat.choose_succ_succ', Nat.choose_zero_succ, add_zero]`. Step case: `rw [Finset.sum_range_succ, ih, Nat.choose_succ_succ' (m + 1) k]`, then `ring`.

### 34-05-ex2 hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/05-ex2-hockey-stick/HockeyStick.lean`; the model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 34-05-st hint 1
The draft splits `hk : k ∈ Finset.range 4` with `fin_cases` and leaves one case as `sorry`. Count the goals right after the split, read the third one, and look at the context before the split for the variable `decide` cannot evaluate.

### 34-05-st hint 2
`fin_cases` makes one goal per element of the finite set, in the order of its elements, with the element in place of `k`; `Finset.range 4` stops before 4. Before the split, the statement mentions a variable of the theorem, and that is what "free variables" in `decide`'s message refers to. After the split, every goal is a computation on numerals.

### 34-05-st hint 3
Run `./prove goals math/chapters/34-combinatorics/demos/FourCasesDraft.lean` to see every step's goals. The proof is `fin_cases hk`, then `all_goals decide`.

### 34-05-st hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/05-st-count-the-cases/CountTheCases.lean`, with `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 34-05 check your explanation
**A good answer, for 34-05-ex2 (hockey stick):**

- *What I proved, and why the statement says what I meant:* "For all natural numbers `n` and `k`, the entries `i.choose k` for `i` from 0 to `n`, which is column `k` of Pascal's triangle down to row `n`, add up to `(n + 1).choose (k + 1)`. The sum runs over `Finset.range (n + 1)`, so it includes row `n` and starts at row 0, where the entries above row `k` are 0."
- *Which hypothesis or definition, if changed, breaks it:* "With `Finset.range n` the sum would stop at row `n - 1`, and the right side would have to be `n.choose (k + 1)`. Pascal's rule is the step: without `Nat.choose_succ_succ'` at row `m + 1` and column `k`, `ih` and the new term do not combine into the next entry."
- *What this proof does not establish:* "Anything about the division formula for `n.choose k`, or about Mathlib's interval version `Nat.sum_Icc_choose`, which I did not use; it trusts Pascal's rule as Mathlib proves it."

**A weak answer:** "I proved the hockey stick by induction and ring."

**Why it is weak:** it names tactics, not the claim. It never says which entries are added, where the sum starts and stops, or which rule of the triangle the step needs.

## Review, AI items, Mixed item and gate

### 34-mx hint 1
Add 0, 1, …, n − 1 and divide by `n`, the number of terms: the claim is that you get `(n − 1) / 2`. Twice the sum is `n * (n − 1)`, so the average is half of `n − 1`. Without `hn`, at `n = 0` the left side divides by 0.

### 34-mx hint 2
Three moves. Find a library fact about the sum of `Finset.range n` over `ℕ` (the search tactics of 11-03, and `hint` of 30-03, help). Move it into `ℚ`: cast both sides, then push the casts inward, with a guard for the `ℕ` subtraction `n - 1`, since `1 ≤ n`. Then clear the denominator with the tactic of 31-04 that needs `(n : ℚ) ≠ 0`, and finish with linear arithmetic.

### 34-mx hint 3
The library fact is `Finset.sum_range_id_mul_two n`. Then `have hq := congrArg (fun x : ℕ => (x : ℚ)) h` and `push_cast [Nat.cast_sub (by omega : 1 ≤ n)] at hq`. Write the guard as `(by omega : 1 ≤ n)`, not `show 1 ≤ n by omega`; the checker accepts only the first form. Put the fact `field_simp` needs in the context with `have hn' : (n : ℚ) ≠ 0 := by exact_mod_cast hn.ne'`, then `field_simp` and `linarith`.

### 34-mx hint 4
The full solution is `math/solutions/chapters/34-combinatorics/exercises/mx-average-of-a-range/AverageOfRange.lean`.

### 34-review hint 1
The teammate claims that the groups of 64-bit flag words, sorted by how many flags are on, add up to all `2 ^ 64` words. That is row 64 of Pascal's triangle. The claim is true; the question is whether their proof is one the course's grader, and a careful reviewer, accepts.

### 34-review hint 2
Delete the `-- GAP` marker and read every failed check: one is about the tactic, one about an axiom. `./prove axioms` shows an axiom that is not one of the standard three. A closed statement that `decide` cannot finish does not need a bigger computation: look for the general law it is one row of (lesson 34-05).

### 34-review hint 3
The law is `Nat.sum_range_choose`; its card is in `demos/ChooseLemmas.lean`. The fix is one line: `exact Nat.sum_range_choose 64`.

### 34-review hint 4
The fixed file is `math/solutions/chapters/34-combinatorics/review/FlagWord.lean`, and a model review comment is in `REVIEW-ANSWER.md` beside it.

### 34-ai1 hint 1
The contract asks for `1 + 2 + … + n`. Before you read any proof, ask which numbers the assistant's definition adds: list the elements of `Finset.range 3`.

### 34-ai1 hint 2
`Finset.range n` starts at 0 and stops before `n` (figure I3401 in 34-01). Let the contract judge: `decide` on `triangle_three` evaluates the definition at 3. To see the numbers themselves, put `#eval (Finset.range 3).sum (fun i => i)` in a scratch file under `math/` that starts with `import Mathlib` (delete it afterwards). For the fix, the set must reach `n`. For `two_mul_triangle`, unfold the definition, induct on `n`, and peel off the last term before you use `ih` (lesson 34-02).

### 34-ai1 hint 3
The fixed definition is `(Finset.range (n + 1)).sum (fun i => i)`. Then `decide` proves both concrete theorems, and the step of `two_mul_triangle` is `rw [Finset.sum_range_succ, mul_add, ih]`, then `ring`.

### 34-ai1 hint 4
The full solution is `math/solutions/chapters/34-combinatorics/ai/1-off-by-one-range/TriangleContract.lean`, and the verdict with its evidence is `ANSWER.md` beside it.

### 34-ai2 hint 1
The claim is that six jobs on five shards always put two different jobs on one shard, and that the assistant proved exactly the contract's statement. Judge the statement, the axioms and the proof, in that order.

### 34-ai2 hint 2
`./prove ai-check … --against` compares the reply's statement with the contract's and lists its axioms; a different namespace is not a different statement. For your own proof, use the pigeonhole lemma of lesson 34-03: the jobs are the pigeons, `Finset.range 5` the holes, `fun i => a i % 5` the map. For the kill, choose five ids that leave five different remainders.

### 34-ai2 hint 3
Your proof can start `obtain ⟨i, hi, j, hj, hne, h⟩ := Finset.exists_ne_map_eq_of_card_lt_of_maps_to (s := Finset.range 6) (t := Finset.range 5) (f := fun i => a i % 5) …`. In the maps-to goal, beta-reduce with `simp only [Finset.coe_range, Set.mem_Iio]` before `Nat.mod_lt`. The kill: `intro h`, then `obtain ⟨i, hi, j, hj, hne, hij⟩ := h (fun i => i)`, `rw [Finset.mem_range] at hi hj`, `omega`.

### 34-ai2 hint 4
The full solution is `math/solutions/chapters/34-combinatorics/ai/2-pigeonhole-ok/ShardAudit.lean`, and the verdict with its evidence is `ANSWER.md` beside it.

### 34-gate hint 1
Four laws. Part 1: `1 + 3 + … + (2n − 1)` is `n ^ 2`. Part 2: row `n` of Pascal's triangle adds up to `2 ^ n`. Part 3: say "two different elements, same remainder", then prove the theorems about your sentence; `holds_family` is pigeonhole. Part 4a: count the pairs (vertex, edge it ends) by vertex and by edge; each edge has two ends. Part 4b: the odd degrees come in an even number when the degrees add up to an even number.

### 34-gate hint 2
Part 1: induction, peel off the last term (34-02), then an algebra closer. Part 2: induction; peel off the *first* term, apply Pascal's rule inside the sum, split the sum in two, and show that the second half is the row again with its terms moved by one (34-05). Part 3: decide the concrete theorems; for `holds_family`, the holes are the remainders, `Finset.range n`, which holds natural numbers, so the map must land in `ℕ`: send `z` to its remainder made a natural number, as `examples/IntRemainders.lean` does for mod 4 (34-03). Part 4a: write each degree as a sum of ones and zeros, swap the two sums, and show that each edge contributes 2; `examples/PairsTwoWays.lean` in 34-04 does this count for the pairs `(x, A)`. Part 4b: the count of odd-degree vertices is a sum of ones and zeros (`Finset.card_filter`); compare each vertex's one or zero with its degree mod 2, then take the whole degree sum mod 2 term by term (`Finset.sum_nat_mod`); `examples/OddCount.lean` in 34-04 works the same argument on a finite set of numbers.

### 34-gate hint 3
Part 1's step: `rw [Finset.sum_range_succ, ih]`, then `ring`. Part 2's step starts `rw [Finset.sum_range_succ', Nat.choose_zero_right]` and `simp only [Nat.choose_succ_succ', Finset.sum_add_distrib, ih]`. Part 3: the definition is `∃ x ∈ s, ∃ y ∈ s, x ≠ y ∧ x % n = y % n`; `holds_family` uses the pigeonhole lemma with `(t := Finset.range n) (f := fun z => (z % (n : ℤ)).toNat)`, and the facts `Int.emod_nonneg` and `Int.emod_lt_of_pos` for `omega`. Part 4a: `simp only [Finset.card_filter]`, `rw [Finset.sum_comm]`; prove `∀ e ∈ edges, (∑ v ∈ verts, if v ∈ ends e then 1 else 0) = 2` with `Finset.sum_ite_mem`, `Finset.inter_eq_right` and `Finset.card_eq_sum_ones`; then `Finset.sum_congr`, `Finset.sum_const`, `smul_eq_mul`. Part 4b: `Finset.card_filter` and `Finset.sum_nat_mod`.

### 34-gate hint 4
The full solution is `math/solutions/chapters/34-combinatorics/gate/CountingGate.lean`. Opening this hint marks the gate "passed with help"; the twin is the retake.

### 34-gate-twin hint 1
Four laws, parallel to the gate's. Part 1: six times `0 ^ 2 + … + n ^ 2` is `n * (n + 1) * (2 * n + 1)`. Part 2: row `n + 1` adds up to twice row `n`. Part 3: the gate's remainder definition, on `ℕ`. Part 4a: count the pairs (player, team) by player and by team; each team has three members. Part 4b: if every degree is odd, the number of vertices is even.

### 34-gate-twin hint 2
Part 1: induction, peel off the last term, multiply out, algebra. Part 2: no induction: peel off the first term of row `n + 1`, apply Pascal's rule inside the sum, and rewrite both copies of row `n` the same way, until `omega` sees one unknown sum. Part 3: on `ℕ`, `x % n < n` holds as soon as `0 < n`, so the map is `fun z => z % n`. Part 4a: write each player's count of teams as a sum of ones and zeros, swap the two sums, and show that each team contributes 3; `examples/PairsTwoWays.lean` in 34-04 does this count for the pairs `(x, A)`. Part 4b: every degree mod 2 is 1, so the sum of the degrees mod 2 is the number of vertices mod 2.

### 34-gate-twin hint 3
Part 1's step: `rw [Finset.sum_range_succ, mul_add, ih]`, then `ring`. Part 2 starts `rw [Finset.sum_range_succ', Nat.choose_zero_right]`, `simp only [Nat.choose_succ_succ', Finset.sum_add_distrib]`. Part 3's `holds_family` maps-to goal ends with `Nat.mod_lt z hn`; `kills_family` uses `Nat.mod_eq_of_lt`. Part 4a: `simp only [Finset.card_filter]`, `rw [Finset.sum_comm]`; prove `∀ t ∈ teams, (∑ p ∈ players, if p ∈ members t then 1 else 0) = 3` with `Finset.sum_ite_mem`, `Finset.inter_eq_right` and `Finset.card_eq_sum_ones`; then `Finset.sum_congr`, `Finset.sum_const`, `smul_eq_mul`. Part 4b: `Finset.sum_nat_mod`, then `Finset.card_univ` and `Finset.card_eq_sum_ones` turn `Fintype.card V` into a sum of ones.

### 34-gate-twin hint 4
The full solution is `math/solutions/chapters/34-combinatorics/gate/twin/CountingGateTwin.lean`.

### 34-gate paper rubric
Score each item 0, 1 or 2; 8 of 10 is a pass.

1. **The two counts.** 2: counts the pairs (guest, handshake the guest took part in), once by guest (the sum of everyone's handshake counts) and once by handshake (each handshake has two guests, so twice the number of handshakes). 1: says "each handshake is counted twice" without naming what is counted. 0: claims the number of handshakes is even (the misconception `handshakes-even`).
2. **Parity of a sum.** 2: a sum of whole numbers has the parity of the number of its odd terms, because even terms add an even amount and two odd terms make an even amount; so the odd-count guests are even in number. 1: the conclusion without the reason. 0: missing.
3. **Checkable ending.** 2: ends with a sentence a reader can check, such as "the sum is even and its even terms add up to an even number, so the odd terms add up to an even number, so there is an even number of them". 1: ends with "therefore" and no link. 0: missing.
4. **The words of the claim (question 2).** 2: a pair shaking hands twice adds 2 to each of the two counts, which keeps every parity, so the claim survives; for a guest shaking their own hand, says that it depends on how that handshake is counted: counted once in that guest's count, a party of one guest who does it is a counterexample; counted twice, as graph theory counts a loop, the claim survives. Each with a small party as evidence. 1: one of the two right. 0: neither.
5. **The two halves and finiteness (questions 3 and 4).** 2: `ends_counted_two_ways` is the double count of item 1, done in Lean on edges given as a finite set; `hs` is the same count for the library graph, given instead of proved; `odd_degree_even` does the parity argument of item 2; the library lemma is left out so that the gate tests the argument, not the lookup; the claim does not say how many guests shook an odd number of hands (zero is allowed), and finiteness comes from `[Fintype V]`. 1: half of this. 0: missing.

### 34-gate-twin paper rubric
Score each item 0, 1 or 2; 6 of 8 is a pass.

1. **Pigeons, holes, map.** 2: the pigeons are the `n + 1` numbers, the holes are the `n` possible remainders 0 to `n − 1`, the map sends a number to its remainder, and every remainder is below `n` because `n ≥ 1`. 1: names two of the three. 0: missing.
2. **The count.** 2: `n + 1` pigeons in `n` holes force two different pigeons into one hole, and those two numbers share a remainder; the answer says the two are different numbers, not one number twice (`pigeons-are-equal`). 1: the count without "different". 0: missing.
3. **Sharpness (question 2).** 2: 0, 1, 2, 3 have four different remainders mod 4, and `kills_family` says this for every `n`. 1: an example without the theorem, or the theorem without an example. 0: missing.
4. **Edge cases and limits (questions 3 and 4).** 2: at `n = 1` every number has remainder 0, so any two different numbers share it; `0 < n` is needed because with `n = 0`, `x % 0` is `x` on `ℕ` (`Nat.mod_zero`), so different numbers always have different remainders and the claim fails for any set of two or more numbers; the theorem names neither the pair nor the number of pairs, and "at least two pairs" needs a statement about two pairs. 1: half of this. 0: missing.
