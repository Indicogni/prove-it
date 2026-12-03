<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 35 · Limits and continuity

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the step-by-step proof states and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## The chapter on one card

Each idea of the chapter appears three times: as a sentence on paper, as a definition you write yourself, and as Mathlib's definition. A bridge lemma connects the last two.

| On paper | The chapter's definition | Mathlib's definition | Bridge |
|---|---|---|---|
| `a` tends to `L`: for every tolerance `ε > 0` there is an index `N` from which on every term is within `ε` of `L` | `TendsTo a L`, which is `∀ ε > 0, ∃ N, ∀ n ≥ N, \|a n - L\| < ε` | `Filter.Tendsto a Filter.atTop (nhds L)` | `Metric.tendsto_atTop` with `Real.dist_eq` (35-04) |
| `f` is continuous at `x`: for every `ε > 0` there is a `δ > 0` such that points within `δ` of `x` have values within `ε` of `f x` | `ContAt f x`, which is `∀ ε > 0, ∃ δ > 0, ∀ y, \|y - x\| < δ → \|f y - f x\| < ε` | `ContinuousAt f x` | `Metric.continuousAt_iff` (35-05) |
| `f` is uniformly continuous: one `δ` serves every point | `UnifCont f`, which is `∀ ε > 0, ∃ δ > 0, ∀ x y, \|y - x\| < δ → \|f y - f x\| < ε` | `UniformContinuous f` | `Metric.uniformContinuous_iff` (35-05) |
| the least upper bound of the values `a 0, a 1, …` | defined on paper in 35-00; read and used in 35-05 | `⨆ n, a n`, read "the supremum over n of a n"; `IsLUB s a` | `isLUB_ciSup`, `le_ciSup`, `ciSup_le` (35-05) |

The order of the quantifiers is part of each definition. In `TendsTo` the threshold `N` is chosen after `ε` and may depend on it; it may not depend on the index `n`, which comes later. In `UnifCont` the window `δ` is chosen before the point `x`.

## 35-00 · Limits on paper, from zero

**The idea.** A sequence of real numbers is a function from ℕ to ℝ: one term for each index 0, 1, 2, and so on, with no last term. The distance between numbers x and y is |x − y|, and a term a n is within a tolerance ε of L when |a n − L| < ε, that is, when it lies in the band from L − ε to L + ε. The sequence tends to L when, for every ε > 0, there is an index N such that every term from index N on is within ε of L. "From some index on" is what "eventually" means.

The order of the quantifiers is part of the meaning. Read it as a game: the sceptic names ε, you answer with N, which may depend on ε, and the sceptic then names an index n ≥ N. With "there is N" moved to the front, N must serve every ε at once, and only sequences that are constant from some index on qualify. Continuity at a point has the same shape: for every band of half-width ε around f(x₀) there is a window of half-width δ around x₀ over which the graph stays inside the band. An upper bound of a sequence is a number at least every term; the least upper bound need not be a term, and completeness says that every nonempty set of reals with an upper bound has one.

**For readers who program.** ε is the tolerance of an approximate-equality assertion and N a warm-up period after which every reading must pass and keep passing. A flaky check that passes infinitely often but also fails infinitely often has no limit. Trying ε = 1/10, 1/100 and 1/1000 is running three test cases; a proof supplies a rule that turns every ε into an N, a function from tolerances to thresholds, which covers inputs no test reached.

**For readers who write proofs.** This is the ε–N definition of a convergent sequence in ℝ, the metric-space limit for d(x, y) = |x − y|. The chapter takes the Archimedean property and the least-upper-bound property as given.

**Worked example** (not an exercise). The sequence 1/(2n + 1) tends to 0. Let ε > 0, and choose a natural number N > 1/ε. For n ≥ N, 2n + 1 > n ≥ N > 1/ε, so 1/(2n + 1) < ε, and the term is positive, so its distance to 0 is the term itself. The threshold that works for 1/(n + 1) works here too, because these terms are smaller; a proof needs some threshold, not the smallest one.

**The real mistake.** Choosing N before looking at ε. `demos/FixedThreshold.lean` picks the threshold 100 straight after `intro ε hε`, and Lean is left with a claim that is false for ε = 1/1000 at n = 100:

```text
error: unsolved goals
case h
ε : ℝ
hε : ε > 0
n : ℕ
hn : n ≥ 100
⊢ |1 / (↑n + 1)| < ε
```

No later line can prove it. The threshold has to be a rule that uses ε, such as "any natural number above 1/ε".

**Read more.** [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), the section "Sequences and Convergence", which writes this definition in Lean. Augustin-Louis Cauchy, *Cours d'analyse* (1821), for limits stated in words; Richard Dedekind, *Stetigkeit und irrationale Zahlen* (1872), for the completeness of the real numbers.

## 35-01 · Your own definition of a limit

**The idea.** The paper definition of a limit becomes one line of Lean, in the same order: `def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε`. Its value is a statement (`Prop`) that you prove, not a test that runs. A proof of `TendsTo a L` makes its moves in the order of the quantifiers: `intro ε hε` takes the tolerance, a threshold `N` is chosen from `ε`, `intro n hn` takes any index from `N` on, and what is left is an inequality about one term. The threshold may depend on `ε`, which came before it, and not on `n`, which comes after. Swap `∃ N` to the front and you get `TendsTo'`, which Lean also accepts and which says something else: one threshold for every tolerance, which only sequences that are constant from some index on can meet. The reciprocal sequence 1/(n + 1) tends to 0 under `TendsTo` (`examples/RecipLimit.lean`) and not under `TendsTo'` (`examples/SwappedFails.lean`).

Two library facts carry the proof. The Archimedean property, `exists_nat_gt`, gives a natural number above any real number, here above `1 / ε`; its conclusion is an `∃`, so you open it with `obtain` before you use the number. And the cast `↑` from ℕ to ℝ is a function that preserves order (`Nat.cast_le`), so `exact_mod_cast` turns `hn : n ≥ N` into `(N : ℝ) ≤ n`, a fact `linarith` can combine with `hN : 1 / ε < ↑N`.

**For readers who program.** `TendsTo` is a contract with an order of moves: for every tolerance a client names, you name a warm-up index, and every later reading must be within tolerance. Your answer is a function of the tolerance. `noncomputable` on `recip` means Lean has no code for real division; you reason about the sequence and never run it.

**For readers who write proofs.** This is the textbook ε–N definition with the index written `a n` instead of aₙ. Lean wants by name what paper leaves implicit: the Archimedean property, the move from ℕ to ℝ, and each inequality step.

**Worked example** (not an exercise). The sequence 10/(n + 1) tends to 0. Let ε > 0 and choose a natural number N > 10/ε. For n ≥ N, n + 1 > 10/ε, so 10/(n + 1) < ε; the term is positive, so its distance to 0 is the term itself. In Lean the threshold comes from `exists_nat_gt (10 / ε)`, and `div_lt_iff₀` clears the fractions, as in the latency spike.

**The real mistakes.** Handing the box to `use`. `demos/UseTheBox.lean` writes `use exists_nat_gt (1 / ε)`, and Lean says it got a proof where it wanted a number:

```text
error: Type mismatch
  exists_nat_gt (1 / ε)
has type
  ∃ n, 1 / ε < ↑n
of sort `Prop` but is expected to have type
  ℕ
of sort `Type`
```

Open it first: `obtain ⟨N, hN⟩ := exists_nat_gt (1 / ε)`, then `use N`. Second, putting the cast in the wrong place: `((1 / (n + 1) : ℕ) : ℝ)` divides in ℕ first and is the sequence 1, 0, 0, …, which also tends to 0 (`demos/WhereTheCastGoes.lean`), a true theorem about the wrong sequence. Third, choosing the threshold above `ε` instead of above `1 / ε`: every later step still elaborates, and the last goal is false (`demos/AboveEpsilon.lean`).

**Read more.** [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), the section "Sequences and Convergence", which proves limits from this definition; the [Mathlib documentation](https://leanprover-community.github.io/mathlib4_docs/) of `exists_nat_gt` and of `Nat.cast_le`.

## 35-02 · Limit laws by hand

**The idea.** A limit law proves a whole family of limits at once: if `a` tends to `A` and `b` tends to `B`, then `a n + b n` tends to `A + B` (`tendsTo_add`); a constant sequence tends to its value (`tendsTo_const`); `c * a n` tends to `c * A` (`tendsTo_const_mul`). Each is proved from `TendsTo` by two moves. The first is a **budget**: decide how far each piece may be off so that the whole is within `ε`. For a sum, the triangle inequality `|x + y| ≤ |x| + |y|` (`abs_add_le`) adds the two distances, so each sequence is asked for `ε / 2`, and the halves add up to `ε`. Halves are a choice, not a rule: any split whose parts add up to at most `ε` works, such as `ε / 3` for three pieces, or `ε / (|c| + 1)` for a factor `c`. The second move is a **threshold past both**: each sequence answers with its own threshold, and the sum's threshold is `max N₁ N₂`, from which both promises are in force; `max_le_iff.mp` splits `n ≥ max N₁ N₂` into the two facts the promises need. The **squeeze** uses the same move with no budget: if `a n ≤ b n ≤ c n` from some index on, and `a`, `c` tend to the same `L`, then past all three thresholds `L - ε < a n ≤ b n ≤ c n < L + ε`.

With the laws proved, new limits are **assembled**: the running mean of the latency spike is `120 + 880 * recip n`, so three laws give its limit (`examples/Assembled.lean`). The laws produce the limit `120 + 880 * 0`, which equals `120` but is not written so; `convert … using 1` accepts the proof and leaves `120 = 120 + 880 * 0`, and `ring` closes it.

**For readers who program.** A budget is an error budget: shares that add up to at most the target. The threshold is a warm-up period; two parts are warm from the later of their warm-up indices on.

**For readers who write proofs.** The textbook proof with ε for each sequence ends at 2ε and says "ε was arbitrary". Lean would need that last step as a lemma; asking for ε/2 up front proves the definition as written.

**Worked example** (not an exercise). The difference law: `a n - b n` is `a n + (-1) * b n`, so the scalar and sum laws give the limit `A + (-1) * B`, which is `A - B`.

**The real mistakes.** Committing to one threshold. `demos/OneThresholdOnly.lean` writes `use N₁`, and the first line that needs `b`'s promise fails:

```text
error: Application type mismatch: The argument
  hn
has type
  n ≥ N₁
but is expected to have type
  n ≥ N₂
```

Use `max N₁ N₂` and split `hn` with `max_le_iff.mp`. Second, asking each sequence for the whole `ε`: every line elaborates, and the proof cannot finish, because the two bounds add up to `ε + ε` (`demos/OverBudget.lean`). Third, handing an assembled law to `exact`: the limit `120 + 880 * 0` is not written `120`, and `exact` refuses with a type mismatch (`demos/LawShape.lean`); use `convert … using 1`, then `ring`.

**Read more.** [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), the section "Sequences and Convergence", which proves the sum law from the same definition; the [Mathlib documentation](https://leanprover-community.github.io/mathlib4_docs/) of `abs_add_le` and of `Filter.Tendsto.add`, Mathlib's sum law for filters.

## 35-03 · Uniqueness and boundedness

**The idea.** Four facts about limits, each proved from the chapter's `TendsTo`.

*A sequence has at most one limit* (`examples/Unique.lean`, figure I142). If `a` tends to `L` and to `M` with `L ≠ M`, ask both promises for the tolerance `|L - M| / 2`. From the index `max N₁ N₂` on, every term would lie within `|L - M| / 2` of both, and the triangle inequality through that term (`abs_sub_le`, with `abs_sub_comm`) makes `|L - M|` less than itself. In Lean the proof starts with `by_contra` (30-01) and ends with `linarith`.

*A sequence with a limit is bounded* (`bounded_of_tendsTo`, figure I3502). The tolerance 1 gives a threshold `N` from which every term has size at most `|L| + 1` (the reverse triangle inequality `abs_sub_abs_le_abs_sub`). The terms before `N` are finitely many, so they have a largest size (`prefix_bounded`, by induction on `N`). The larger of the two bounds covers every index.

*Some sequences have no limit.* The alternating sequence `alt` jumps between 1 and −1, and no band of half-width 1 holds both (`examples/NeverSettles.lean`, figure I3505). The counting sequence 0, 1, 2, … is unbounded, so by the second fact it has no limit. The second fact does not run backwards: `alt` is bounded and has no limit.

*A sequence with a limit is Cauchy* (the Stretch): ask for `ε / 2`, and any two terms past the threshold are within `ε` of each other, going through `L`. The converse needs the completeness of ℝ: in ℚ, the decimal approximations 1, 1.4, 1.41, … of √2 are Cauchy and have no rational limit.

**For readers who program.** `alt` is a health-check flag that flips on every tick. An alert that fires when the flag "settles within 1 of some value" never fires, for any value. Boundedness is capacity planning: the steady state needs `|L| + 1`, the warm-up needs its own peak, and you provision the larger.

**For readers who write proofs.** These are the textbook arguments, with each step named: the positivity of `|L − M|` from `L ≠ M` (`abs_pos`, `sub_ne_zero`), the index past two thresholds, and the induction that paper hides in "finitely many terms have a maximum". Uniqueness holds in any Hausdorff space; Mathlib's `tendsto_nhds_unique` (35-04) asks for `T2Space`.

**Worked example** (not an exercise). The sequence 3, 0, 3, 0, … has no limit. Suppose it tends to `L`, and take the tolerance 3/2. Past the threshold there is an even index, where the term is 3, and an odd one, where it is 0. Then `|3 − L| < 3/2` and `|0 − L| < 3/2`, so `3 ≤ |3 − L| + |L − 0| < 3`, which is impossible. Any tolerance up to half the gap, here 3/2, works.

**The real mistakes.** Bounding only the tail. `demos/TailOnly.lean` chooses `|L| + 1`, splits on `n ≥ N`, proves the case past the threshold and stops. Lean reports the other case:

```text
error: unsolved goals
case neg
a : ℕ → ℝ
L : ℝ
h : TendsTo a L
N : ℕ
hN : ∀ n ≥ N, |a n - L| < 1
n : ℕ
hn : ¬n ≥ N
```

Nothing in that context bounds `a n`. Second, choosing the tolerance `|L - M|` in the uniqueness proof: the two bands then overlap, and the distances add up to less than `2 * |L - M|`, which contradicts nothing. Third, believing the converse of boundedness: the alternating sequence refutes it.

**Read more.** [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), the section "Sequences and Convergence", which proves uniqueness of limits from an ε–N definition; the [Mathlib documentation](https://leanprover-community.github.io/mathlib4_docs/) of `abs_sub_le` and of `tendsto_nhds_unique`.

## 35-04 · Mathlib's limits

**The idea.** Mathlib writes "a tends to L" as `Tendsto a atTop (nhds L)`. It is a different definition from the chapter's `TendsTo`, with the same meaning for sequences of reals, and a theorem connects them. A *filter* is a collection of sets called *large*, closed under taking bigger sets and under intersecting two of them, with the whole set large. `atTop` on ℕ makes the sets that contain a tail, every index from some N on, large; `nhds L` makes the neighbourhoods of L large, the sets that contain an interval around L. `∀ᶠ n in atTop, P n`, read "for all n, eventually, P n", says that the indices where P holds form a large set: P holds from some index on (`Filter.eventually_atTop`). `Tendsto a atTop (nhds L)` says that, for every neighbourhood of L, the indices whose terms land in it form a large set. With the neighbourhood taken to be a band of half-width ε, that is the chapter's definition.

The bridge `tendsTo_iff_tendsto` (`examples/Bridge.lean`) is proved by `rw [Metric.tendsto_atTop]`, which restates Mathlib's side with ε, N and `dist`, and `Real.dist_eq`, which says that `dist x y` on ℝ is `|x - y|`. With the bridge, every Mathlib theorem about `Tendsto` becomes a theorem about `TendsTo`: `tendsto_one_div_add_atTop_nhds_zero_nat` gives `TendsTo recip 0`, and `tendsto_nhds_unique` gives uniqueness of limits.

`filter_upwards [h₁, h₂] with n hp hq` combines two eventually-facts: the indices where both hold form a large set (intersection), so it is enough to prove the goal at one index `n` where both hold. It replaces the `max N₁ N₂` of 35-02.

Mathlib's limit laws build new limits with no ε at all. `(n + 1)/(2n + 3)` is `1/(2 + 1/(n + 1))`, so the constant law `tendsto_const_nhds`, the sum law `Filter.Tendsto.add` and the quotient law `Filter.Tendsto.div` (whose side condition is that the limit below is not 0) give the limit `1/2`, and the bridge turns it into `TendsTo` (`examples/ByComposition.lean`). The squeeze is `tendsto_of_tendsto_of_tendsto_of_le_of_le`: the damped alternating sequence lies between `-recip n` and `recip n`, and both tend to 0.

**For readers who program.** `Filter` is an interface, and `atTop` and `nhds L` are two of its values; `Tendsto`, `map` and `∀ᶠ` are operations on it. A lemma about the interface holds for every value, which is why Mathlib states limits of sequences, of functions at a point and at infinity with one definition. An eventually-fact is a guarantee whose start you do not know; `filter_upwards` combines guarantees without computing where they start.

**For readers who write proofs.** The neighbourhood filter is the topology of ℝ seen at one point, and `Tendsto f l₁ l₂` is "preimages of `l₂`-large sets are `l₁`-large". Filters are due to Cartan; the metric lemmas `Metric.tendsto_atTop` and `Metric.tendsto_nhds` are where the general definition meets ε.

**Worked example** (not an exercise). The latency mean `spikeMean` is eventually below 130 ms, and the error rate `recip` is eventually below 1/10; so eventually both hold (`examples/EventuallyBoth.lean`). The error-rate fact by itself goes through `Filter.eventually_atTop`: offer the index 10, and for `n ≥ 10` the rate is 1/(n + 1), at most 1/11. The combination is one line: `filter_upwards [h1, h2] with n hr hs`, then `exact ⟨hr, hs⟩`.

**The real mistakes.** Using Mathlib's limit as if it were `TendsTo`. `demos/FilterNotEpsilon.lean` applies `h : Tendsto a atTop (nhds L)` to a tolerance, and Lean says the first argument must be a proof that a set is a neighbourhood of L:

```text
error: Application type mismatch: The argument
  ε
has type
  ℝ
of sort `Type` but is expected to have type
  ?m.1 ∈ nhds L
```

Restate first, with `rw [Metric.tendsto_atTop] at h`. Second, reading `intro ε hε` on a `Tendsto` goal as a tolerance: it introduces a set and its membership in `nhds L` (`demos/TendstoUnfolds.lean`). Third, reading "eventually" as "infinitely often": the alternating sequence is 1 infinitely often and never eventually 1.

**Read more.** [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), the chapter "Topology", section "Filters"; the [Mathlib documentation](https://leanprover-community.github.io/mathlib4_docs/) of `Filter.Tendsto`, `Metric.tendsto_atTop` and `Filter.Eventually`.

## 35-05 · Continuity and big theorems as tools

**The idea.** Continuity at a point is a limit with a window: `ContAt f x` says that for every tolerance `ε > 0` there is a window `δ > 0` such that every `y` within `δ` of `x` has `f y` within `ε` of `f x`. The window is chosen after the tolerance and after the point, so it may depend on both. Move "for every point" after the window and you get uniform continuity, `UnifCont f`: one window must serve every point. The square function is continuous at every point (`examples/ContinuityByHand.lean` proves it at 1, with the window `min 1 (ε / 3)`) and not uniformly continuous (`examples/NotUniform.lean`: at tolerance 1, any window `δ` fails at the points `1/δ` and `1/δ + δ/2`).

Some theorems are too deep to reprove in a lesson; you use them as tools. A theorem is a checklist: its conclusion is yours once every hypothesis is discharged, and `apply` hands the hypotheses it cannot fill back to you as goals. The intermediate value theorem `intermediate_value_Icc` asks for `a ≤ b` and `ContinuousOn f (Set.Icc a b)`, and concludes that every value between `f a` and `f b` is taken on `[a, b]`. Applied to `∃ c ∈ Set.Icc (1 : ℝ) 2, c * c = 2`, it leaves continuity on the interval and the fact that 2 lies between `1 * 1` and `2 * 2`. Monotone convergence `tendsto_atTop_ciSup` asks for `Monotone f` and `BddAbove (Set.range f)`, and concludes that `f` tends to its supremum `⨆ i, f i`. An upper bound of a sequence is a number at least every term; the least upper bound is an upper bound with no smaller one, and need not be a term. `IsLUB s a` is Mathlib's "a is the least upper bound of s", and `isLUB_ciSup` says that `⨆ i, f i` is one when the values are bounded above.

The continuity slot can be discharged by hand, as a term built from `continuous_id`, `Continuous.mul`, `Continuous.sub` and `continuous_const`, or by the tactic `fun_prop`, which does the same assembly and proves `Continuous`, `ContinuousOn` or `ContinuousAt` for a function built from continuous pieces. It fails on a piece it has no fact for, such as a division by a value that may be 0.

**For readers who program.** Using a theorem is calling a function whose arguments are proofs. The type checker will not let you skip an argument; a hypothesis left out is a compile error, not a warning. Bisection finds a root by halving an interval where the sign changes; the intermediate value theorem is why there is a root to find. Neither proves anything about a `Float` implementation.

**For readers who write proofs.** The square bracket arguments are hypotheses too: `ConditionallyCompleteLinearOrder α` is completeness, which ℝ has and ℚ lacks, and over ℚ the theorem is false (no rational number squares to 2). Mathlib's `ContinuousAt` and `UniformContinuous` are filter statements; `Metric.continuousAt_iff` and `Metric.uniformContinuous_iff` restate them with ε, δ and `dist`.

**Worked example** (not an exercise). The function `x * x * x` is continuous on `[0, 2]`, with value 0 at 0 and 8 at 2, so the intermediate value theorem gives a `c` in `[0, 2]` with `c * c * c = 5`: a cube root of 5. The Lean proof is the one in `examples/SqrtTwo.lean` with the interval `[0, 2]`, the hypothesis `(0 : ℝ) ≤ 2` and the continuity term `((continuous_id.mul continuous_id).mul continuous_id).continuousOn`; the value goal, 5 between `0 * 0 * 0` and `2 * 2 * 2`, closes the same way.

**The real mistakes.** Offering `Continuous f` where the theorem asks for `ContinuousOn f (Set.Icc a b)`. `demos/EverywhereNotOn.lean` does it, and Lean refuses:

```text
error: Type mismatch
  hc
has type
  Continuous fun x => x * x
but is expected to have type
  ContinuousOn (fun a => a * a) (Set.Icc 1 2)
```

Restrict it with `.continuousOn`. Second, choosing a uniform window from the point: in `UnifCont` the point does not exist yet when `δ` is chosen, and Lean says "Unknown identifier `x`" (`demos/DeltaBeforeX.lean`). Third, reading the least upper bound as the largest term: the climbing sequence has no largest term, and its supremum 1 is not one of its values.

**Read more.** [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), the chapter "Topology", sections "Metric spaces" and "Topological spaces"; the [Mathlib documentation](https://leanprover-community.github.io/mathlib4_docs/) of `intermediate_value_Icc` and `tendsto_atTop_ciSup`. Bernard Bolzano, *Rein analytischer Beweis* (1817), for the intermediate value theorem proved from the completeness of the reals.
