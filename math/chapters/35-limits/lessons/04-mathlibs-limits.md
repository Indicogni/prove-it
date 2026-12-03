---
id: 35-04
title: Mathlib's limits
minutes: 44
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [filter_upwards]
constructs: [Filter.Tendsto, Filter.atTop, nhds, "∀ᶠ", Metric.tendsto_atTop, Real.dist_eq, Metric.tendsto_nhds, Filter.eventually_atTop, tendsto_nhds_unique, Filter.Tendsto.add, tendsto_one_div_add_atTop_nhds_zero_nat, tendsto_const_nhds, abs_sub, dist, Filter.Tendsto.div, tendsto_of_tendsto_of_tendsto_of_le_of_le, Filter.Tendsto.neg, add_zero, neg_zero, neg_div, funext]
requires: []
lens: both
lab: proof-theater
lab_model: 35-limits/examples/SumByFilters
figures: [I111]
recall: [35-03-a, 32-01-a, 35-02-a]
skills: [intent, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back, and each has a job here. Uniqueness of limits ({{lesson 35-03}}): at the end of this lesson you get it again, from the library, in one line. A set is a predicate ({{lesson 32-01}}): Mathlib's limits are stated with collections of sets, so "the set of indices where the term is close to L" becomes an object you can name. The threshold past two others ({{lesson 35-02}}): the sum law needed `max N₁ N₂` (read "max of N one and N two"), and this lesson moves that step into the definition, where a single tactic does it.

## COMMIT

So far the chapter has used its own definition: `TendsTo a L`, read "a tends to L", is `∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε`. Here ε, read "epsilon" and typed `\epsilon`, is the tolerance, and `|a n - L|`, read "the absolute value of a n minus L", is the distance from the term to L. Mathlib, the library the math part of this course uses, has its own. It writes "the sequence `a` tends to `L`" as `Tendsto a atTop (nhds L)`. Read `atTop` as "as the index grows without bound" and `nhds L` as "near L"; this lesson explains both from zero.

```commit
id: a
kind: choice
prompt: Mathlib states "recip tends to 0" as `Tendsto recip atTop (nhds 0)`. Compared with your `TendsTo recip 0`, it is:
choice: x | A different notion of limit; some sequences of reals tend to a number under one and not under the other. | misc=library-limit-disagrees
choice: y | The same meaning with a different definition; a theorem proves them equivalent. | correct
choice: z | The same definition, printed differently; Lean reads them as one statement once it unfolds the names. | misc=M56
feedback: x | Mathlib's definition is more general: it speaks about limits of many kinds, not only of sequences. For a sequence of real numbers it accepts exactly the sequences yours accepts, and a theorem in this lesson proves it. A library whose limits disagreed with the textbook's would be a library with a bug.
feedback: y | Right. Two definitions, one meaning for sequences of reals, and a proved bridge between them.
feedback: z | If it were the same definition, Lean would accept a proof of one as a proof of the other. It does not: `Tendsto` unfolds to a statement about collections of sets, not to ε and N. The meaning agrees for sequences of reals, but that takes a proof.
```

Mathlib also has a word for "from some index on": `∀ᶠ n in atTop, P n`. The symbol `∀ᶠ` is read "for all, eventually". You will mostly read it; to type it, write `\forall` and then `\^f`.

```commit
id: b
kind: choice
prompt: `∀ᶠ n in atTop, P n` is read "for all n, eventually, P n". What does it say?
choice: x | P holds at the last index. | misc=eventually-means-at-the-end
choice: y | P holds for every n from some index on. | correct
choice: z | P holds for infinitely many n. | misc=eventually-means-infinitely-often
feedback: x | The indices 0, 1, 2, … have no last one ({{lesson 35-00}} if your path took it, or {{lesson 35-01}}). "Eventually" is a statement about every index after some point, forever.
feedback: y | Right: there is an N with P n for every n ≥ N. That is the last part of `TendsTo`, given its own symbol.
feedback: z | Infinitely many is weaker. The alternating sequence equals 1 at infinitely many indices, the even ones, and is never 1 from some index on, because every odd index after that point breaks it. Mathlib calls "infinitely many" *frequently*.
```

## LAB

:::lab proof-theater model=35-limits/examples/SumByFilters caption="What you're looking at: the sum law of 35-02 stated with Mathlib's Tendsto, one tactic at a time, with the goal and hypotheses Lean shows after each step. Step with Next and Previous, or the arrow keys."
Before you step, recall how {{lesson 35-02}} proved the sum law: two thresholds, `max N₁ N₂`, then {{name max_le_iff}} to split `n ≥ max N₁ N₂`. Look for those steps here. Before the `filter_upwards` step, predict what the context will hold after it.
:::

:::reveal a
"The same meaning with a different definition; a theorem proves them equivalent." The file `math/chapters/35-limits/demos/TendstoUnfolds.lean` shows what `Tendsto` is: an inequality between two collections of sets. Nothing in it mentions ε, N or an absolute value. The file `math/chapters/35-limits/examples/Bridge.lean` proves, for every sequence of reals `a` and every real `L`:

```lean
theorem tendsTo_iff_tendsto (a : ℕ → ℝ) (L : ℝ) :
    TendsTo a L ↔ Tendsto a atTop (nhds L) := by
```

So the two definitions accept exactly the same sequences, and a proof of one becomes a proof of the other by a theorem, not by reading. REASON builds both halves of that sentence.
:::

:::reveal b
"P holds for every n from some index on." Mathlib's card says so, in its general form. At the indices `α = ℕ` it reads: "eventually p" is the same as "there is an `a` such that p holds at every `b ≥ a`":

```lean
/--
info: Filter.eventually_atTop.{u_3} {α : Type u_3} [Preorder α] [IsDirectedOrder α]
  {p : α → Prop} [Nonempty α] : (∀ᶠ (x : α) in Filter.atTop, p x) ↔ ∃ a, ∀ (b : α), a ≤ b → p b
-/
#guard_msgs (whitespace := lax) in
#check Filter.eventually_atTop
```

In the LAB, look at the `filter_upwards` step: before it, the hypotheses say "eventually the distance is below ε / 2"; after it, there is one index `n` and both facts hold at it. No threshold was named, and no `max` appeared. That step is the new tactic of this lesson.
:::

## REASON

### Filters from zero

A *filter* on the indices is a collection of sets of indices, called the *large* sets, with three rules:

1. the set of all indices is large;
2. a set that contains a large set is large;
3. the intersection of two large sets is large, that is, the indices that lie in both.

`atTop` is the filter whose large sets are the ones that contain a *tail*, every index from some N on. The rules hold: a tail from 0 is all of ℕ; anything containing a tail contains that tail; and two tails, from N₁ and from N₂, intersect in the tail from the later of the two. The even indices are not large: after every point they still miss an odd index.

:::figure I111 caption="What you're looking at: the large sets of atTop, step by step: tails are large, the even indices are not; a set containing a tail is large; two tails meet in a tail; a band pulls back to a tail." misread="filters are a different notion of limit"

Now `∀ᶠ n in atTop, P n` has a precise meaning: the set of indices `n` with `P n` is large. For `atTop`, that is "P holds from some index on", the card in reveal b.

:::familiar math
On the values, `nhds L`, read "the neighbourhoods of L", is the filter whose large sets are the *neighbourhoods* of L. In ℝ, a neighbourhood of L is a set that contains an open interval around L: some band from L − ε to L + ε with ε > 0. The band itself is a neighbourhood, and so is any bigger set.
:::

### What `Tendsto` is

Ask Lean for the type of `Tendsto`, from `demos/TendstoUnfolds.lean`:

```lean
/--
info: @Filter.Tendsto : {α : Type u_1} → {β : Type u_2} → (α → β) → Filter α → Filter β → Prop
-/
#guard_msgs in
#check @Filter.Tendsto
```

It takes a function from `α` to `β`, a filter on `α` and a filter on `β`, and returns a statement. For a sequence, `α` is ℕ (the indices), `β` is ℝ (the values), the first filter is `atTop` and the second is `nhds L`. After `open Filter`, the chapter's files write `Tendsto` and `atTop` for `Filter.Tendsto` and `Filter.atTop`. Two theorems of the same demo unfold the definition, and Lean accepts `Iff.rfl` for each: both sides are the same statement once definitions are unfolded.

```lean
theorem tendsto_is_le (a : ℕ → ℝ) (L : ℝ) :
    Filter.Tendsto a Filter.atTop (nhds L) ↔ Filter.map a Filter.atTop ≤ nhds L := Iff.rfl
```

```lean
theorem filter_le_is_sets (f g : Filter ℝ) : f ≤ g ↔ ∀ s ∈ g, s ∈ f := Iff.rfl
```

Both lines are about large sets. `f ≤ g` between filters means: every set `g` calls large, `f` calls large too. `map a atTop`, read "atTop mapped by a", carries `atTop` over to the values: a set `s` of values is large for it when its *preimage*, the set of indices whose terms land in `s`, is large for `atTop`. Put the two together: `Tendsto a atTop (nhds L)` means "every set that `nhds L` calls large has a preimage that `atTop` calls large". That is a "for every" over sets, followed by an "if".

:::fold Write something before opening: a proof of `TendsTo a L` starts `intro ε hε`. What do the same two words introduce when the goal is `Tendsto a atTop (nhds L)`?
They introduce what the definition starts with: a set and the fact that it lies in `nhds L`. The names are yours; Lean does not read them. Calling the set `ε` does not make it a tolerance.
:::

The demo's last proof does exactly that:

:::state 35-limits/demos/TendstoUnfolds@s1 after

`intro` succeeded: `ε` is a `Set ℝ`, a set of real numbers ({{lesson 32-01}}), and `hε` says it belongs to `nhds L`. The goal asks for that set to belong to `map a atTop`. No positive number appears.

:::misconception M56 src=math/chapters/35-limits/demos/TendstoUnfolds.lean
If you chose "the same definition, printed differently", this state is the evidence against it: the same two words introduce a set, not a tolerance. Mathlib's definitions are often more general than the textbook's, here limits along any filter, and bridge lemmas connect them to the textbook form.
:::

Now read `Tendsto a atTop (nhds L)` with these words: for every neighbourhood of L, the indices whose terms land in it form a large set, that is, from some index on every term lands in it. Take the neighbourhood to be the band of half-width ε, and the sentence becomes "from some index on, every term is within ε of L", the chapter's definition.

:::deeper Why the two definitions agree
Every band of half-width ε is a neighbourhood, which gives one direction. In the other direction, every neighbourhood contains such a band, so a sequence that eventually enters every band eventually enters every neighbourhood. The bridge below writes this argument in Lean.
:::

:::deeper Why state limits this way?
With other filters, the same definition covers limits at a point, at infinity, from the left, and more, so a theorem proved once about `Tendsto` holds for all of them.
:::

### When the definitions are mixed up

A proof that treats Mathlib's limit as `TendsTo` fails in a readable way. `demos/FilterNotEpsilon.lean` applies `h : Tendsto a atTop (nhds L)` to a tolerance, as it would a hypothesis `TendsTo a L`:

:::read-the-error 35-limits/demos/FilterNotEpsilon
- Lean reports line {{fact 35-limits/demos/FilterNotEpsilon first_error_line}}, at the argument `ε` inside `h ε hε`.
- "The argument ε has type ℝ … but is expected to have type ?m.1 ∈ nhds L": `h` can be applied, as every "for every" can, but its first argument must be a proof that some set (the placeholder `?m.1`) is a neighbourhood of L. A real number is not such a proof. The second error, about `rcases`, follows from the first: the pattern had nothing to take apart.
- The cause: `h` is stated with Mathlib's definition, which talks about sets, and the proof uses it with the chapter's, which talks about tolerances.
- The fix: restate `h` first with `rw [Metric.tendsto_atTop] at h`, after which `h ε hε` works and gives distances, which {{name Real.dist_eq}} turns into absolute values; or cross the bridge below.
:::

Three cards from `demos/LimitCards.lean` do the restating, and the note below prints them: {{name Metric.tendsto_atTop}} states Mathlib's limit with ε and N, and a distance `dist x y`, read "the distance from x to y", in place of the bars; `Real.dist_eq` says that on ℝ the distance is `|x - y|`; {{name Metric.tendsto_nhds}} keeps "eventually" in place of N.

:::deeper The three cards, read at a sequence of reals
Read them as {{lesson 35-01}} taught. The first is the bridge from Mathlib's side. At a sequence of reals it reads: `u` tends to `a` exactly when, for every ε > 0, there is an N such that every term from N on has distance less than ε from `a`; `dist x y` is read "the distance from x to y":

```lean
/--
info: Metric.tendsto_atTop.{u, v} {α : Type u} {β : Type v} [PseudoMetricSpace α] [Nonempty β]
  [SemilatticeSup β] {u : β → α} {a : α} : Filter.Tendsto u Filter.atTop (nhds a)
  ↔ ∀ ε > 0, ∃ N, ∀ n ≥ N, dist (u n) a < ε
-/
#guard_msgs (whitespace := lax) in
#check Metric.tendsto_atTop
```

On ℝ the distance is the absolute value of the difference, the same `|x - y|` your definition uses:

```lean
/--
info: Real.dist_eq (x y : ℝ) : dist x y = |x - y|
-/
#guard_msgs (whitespace := lax) in
#check Real.dist_eq
```

The third keeps "eventually" instead of naming N: `u` tends to `a` when, for every ε > 0, eventually the distance is less than ε. The LAB proof restates with this one:

```lean
/--
info: Metric.tendsto_nhds.{u, v} {α : Type u} {β : Type v} [PseudoMetricSpace α] {f : Filter β}
  {u : β → α} {a : α} : Filter.Tendsto u f (nhds a) ↔ ∀ ε > 0, ∀ᶠ (x : β) in f, dist (u x) a < ε
-/
#guard_msgs (whitespace := lax) in
#check Metric.tendsto_nhds
```
:::

### The bridge

`examples/Bridge.lean` proves `tendsTo_iff_tendsto`, the statement in reveal a. Its first step restates Mathlib's side with `Metric.tendsto_atTop`:

:::state 35-limits/examples/Bridge@b1 after

Now the two sides differ in one place: `|a n - L|` inside `TendsTo`, and `dist (a n) L` on the right. `constructor` splits the `↔` ({{lesson 05-04}}). Each direction takes a tolerance, obtains the promised `N`, offers it back, takes an index, and rewrites with `Real.dist_eq` (backwards, `←`, in the second direction). In the first direction, after the rewrite:

:::state 35-limits/examples/Bridge@b7 after

`hN n hn` closes it.

:::deeper The bridge a second time, shorter
The same file proves the bridge a second time:

```lean
theorem tendsTo_iff_tendsto' (a : ℕ → ℝ) (L : ℝ) :
    TendsTo a L ↔ Tendsto a atTop (nhds L) := by
  rw [Metric.tendsto_atTop] -- @at r1
  rfl -- @at r2
```

`rfl` works because `dist x y` on ℝ is `|x - y|` by definition, which `Real.dist_eq` states: after the rewrite, the two sides are the same statement once definitions are unfolded ({{lesson 07-01}}).
:::

### Combining "eventually" facts: `filter_upwards`

{{lesson 35-02}} proved the sum law with two thresholds and their maximum. With filters, the hypotheses say "eventually", and the step that combined the thresholds becomes rule 3 of a filter: the intersection of two large sets is large. One tactic applies it. {{tactic filter_upwards}} works on a goal `∀ᶠ x in f, Q x`:

- `filter_upwards [h₁, h₂]` takes hypotheses `h₁ : ∀ᶠ x in f, P₁ x` and `h₂ : ∀ᶠ x in f, P₂ x`, and leaves the goal "for every `x`, if `P₁ x` and `P₂ x` then `Q x`";
- `with n hp hq` names that `x` and the two facts, as `intro` would.

:::deeper Why is `filter_upwards` enough?
The indices where both facts hold form a large set, by rule 3. If `Q` holds at each of those indices, the indices where `Q` holds contain a large set, so they form a large set, by rule 2. Both of 35-02's moves, the `max` and the split of `n ≥ max N₁ N₂`, happen inside that argument, once, in Mathlib.
:::

:::deeper Which rule of a filter does `max N₁ N₂` correspond to?
Rule 3, the intersection. The tail from `N₁` and the tail from `N₂` are two large sets, and their intersection is the tail from `max N₁ N₂`. Naming that index is how 35-02 proved rule 3 for `atTop` by hand, inside one proof.
:::

Two examples of one shape:

:::two-handed code name="two alerts, eventually both"
After a deploy the first request fails, slowly; every later request succeeds, fast. The error rate after `n + 1` requests is then `recip n`, one failed request out of `n + 1` so far, the reciprocal sequence under another name, and the mean latency is `spikeMean n`, the latency spike. Two alerts watch them, one per threshold in the statement below, and each goes quiet eventually. Are both quiet together, from some request on? `examples/EventuallyBoth.lean`:

```lean
theorem eventually_both (h1 : ∀ᶠ n in atTop, recip n < 1 / 10)
    (h2 : ∀ᶠ n in atTop, spikeMean n < 130) :
    ∀ᶠ n in atTop, recip n < 1 / 10 ∧ spikeMean n < 130 := by
  filter_upwards [h1, h2] with n hr hs -- @at e1
  exact ⟨hr, hs⟩ -- @at e2
```

After the first line the context holds one request index `n` and both facts about it, `hr` and `hs`; nobody chose a request index.
:::

:::two-handed math name="the sum law with filters"
The LAB proof, `examples/SumByFilters.lean`. `rw [Metric.tendsto_nhds] at *` restates both hypotheses and the goal: `at *` means in every hypothesis and in the goal. After `intro ε hε`, ε is a real number again, because the restated goal starts with `∀ ε > 0`. Then the key line:

```lean
  filter_upwards [ha (ε / 2) (half_pos hε), hb (ε / 2) (half_pos hε)] with n h₁ h₂ -- @at f3
```

`ha (ε / 2) (half_pos hε)` is "eventually the distance from `a n` to `A` is below ε / 2", and likewise for `b`. After the line, one index `n` carries both facts, and the rest is 35-02's arithmetic: rewrite distances as absolute values, split the error into the two errors, and finish with the triangle inequality {{name abs_add_le}}. The `max N₁ N₂` of 35-02 does not appear: rule 3 of the filter did that work.
:::

:::deeper Where the alerts' hypotheses come from
`examples/EventuallyBoth.lean` also proves `h1` itself (`errorRate_quiet`), by turning "eventually" into "there is an N" with the card in reveal b.
:::

The Core proves the difference law the same way; the card it needs is in the note below.

:::deeper A card for the Core
The difference law needs the triangle inequality for a difference. At ℝ this card reads `|a - b| ≤ |a| + |b|`:

```lean
/--
info: abs_sub.{u_1} {G : Type u_1} [AddCommGroup G] [LinearOrder G] [IsOrderedAddMonoid G]
  (a b : G) : |a - b| ≤ |a| + |b|
-/
#guard_msgs (whitespace := lax) in
#check abs_sub
```
:::

### What the library already knows

With the bridge, a theorem Mathlib proves about `Tendsto` becomes a theorem about `TendsTo`. Two cards. At ℝ the first reads: 1/(n + 1) tends to 0, the reciprocal sequence (`↑n` is read "cast n", the index seen as a real number):

```lean
/--
info: tendsto_one_div_add_atTop_nhds_zero_nat.{u_4} {𝕜 : Type u_4} [DivisionSemiring 𝕜] [CharZero 𝕜]
  [TopologicalSpace 𝕜] [ContinuousSMul ℚ≥0 𝕜] :
  Filter.Tendsto (fun n => 1 / (↑n + 1)) Filter.atTop (nhds 0)
-/
#guard_msgs (whitespace := lax) in
#check tendsto_one_div_add_atTop_nhds_zero_nat
```

{{lesson 35-01}} proved `TendsTo recip 0` step by step; the Warm-up gets it from this card and the bridge in one line. At a sequence of reals the second reads: if `f` tends to `a` and to `b`, then `a = b`:

```lean
/--
info: tendsto_nhds_unique.{u_1, u_2} {X : Type u_1} {Y : Type u_2} [TopologicalSpace X]
  [T2Space X] {f : Y → X} {l : Filter Y} {a b : X} [l.NeBot] (ha : Filter.Tendsto f l (nhds a))
  (hb : Filter.Tendsto f l (nhds b)) : a = b
-/
#guard_msgs (whitespace := lax) in
#check tendsto_nhds_unique
```

{{lesson 35-03}} proved uniqueness from the definition; borrowed through the bridge, it is one line, in the note below.

:::deeper Uniqueness, borrowed
The bracket `[l.NeBot]` asks that the filter has no empty large set, which `atTop` on ℕ satisfies. Borrowed, uniqueness is one line:

```lean
theorem tendsTo_unique {a : ℕ → ℝ} {L M : ℝ} (hL : TendsTo a L) (hM : TendsTo a M) : L = M :=
  tendsto_nhds_unique ((tendsTo_iff_tendsto a L).mp hL) ((tendsTo_iff_tendsto a M).mp hM)
```

`.mp` crosses the bridge from your side to Mathlib's, twice; Mathlib's theorem does the rest.
:::

### Limits by composition

A new limit need not go back to ε and N. {{lesson 35-02}} built limits from smaller ones by hand, one budget and one threshold per law; Mathlib has the same laws proved for `Tendsto`, and they fit together. Take the term (n + 1)/(2n + 3). Divide its top and bottom by n + 1: it is 1/(2 + 1/(n + 1)), a constant over a constant plus the reciprocal sequence (`ratio_eq` in `examples/ByComposition.lean` checks the algebra). Each piece has a law: a constant sequence tends to its value ({{name tendsto_const_nhds}}, card above); a sum tends to the sum of the limits ({{name Filter.Tendsto.add}}); a quotient tends to the quotient of the limits when the limit below is not 0. At a sequence of reals the last card reads: if `f` tends to `a`, `g` tends to `b` and `b ≠ 0`, then `f n / g n` tends to `a / b`:

```lean
/--
info: Filter.Tendsto.div.{u_1, u_3} {α : Type u_1} {G₀ : Type u_3} [GroupWithZero G₀]
  [TopologicalSpace G₀] [ContinuousInv₀ G₀] [ContinuousMul G₀] {f g : α → G₀} {l : Filter α}
  {a b : G₀} (hf : Filter.Tendsto f l (nhds a)) (hg : Filter.Tendsto g l (nhds b)) (hy : b ≠ 0)
  : Filter.Tendsto (f / g) l (nhds (a / b))
-/
#guard_msgs (whitespace := lax) in
#check Filter.Tendsto.div
```

The proof assembles the three laws:

```lean
theorem ratio_tendsto : Tendsto ratio atTop (nhds (1 / 2)) := by
  have hden : Tendsto (fun n : ℕ => 2 + 1 / ((n : ℝ) + 1)) atTop (nhds (2 + 0)) := -- @at q1
    tendsto_const_nhds.add tendsto_one_div_add_atTop_nhds_zero_nat
  rw [add_zero] at hden -- @at q2
  have h : Tendsto (fun n : ℕ => 1 / (2 + 1 / ((n : ℝ) + 1))) atTop (nhds (1 / 2)) := -- @at q3
    tendsto_const_nhds.div hden (by norm_num)
  rw [funext ratio_eq] -- @at q4
  exact h -- @at q5
```

`hden` is the sum law applied to two cards, and it names its limit `2 + 0`; `rw [add_zero] at hden` writes that as 2. `h` is the quotient law, with `norm_num` checking the side condition `2 ≠ 0`. {{name funext}} turns `ratio_eq`, an equation at every index, into an equation between sequences, so the rewrite replaces `ratio` by its assembled form, and `h` closes the goal. No ε and no N appear: each law carries its own inside. The bridge then gives `TendsTo ratio (1 / 2)` in one line (`ratio_tendsTo`).

The squeeze of {{lesson 35-02}} is a law too. At sequences of reals its card reads: if `g` and `h` tend to the same `a` and `g n ≤ f n ≤ h n` at every index, then `f` tends to `a`:

```lean
/--
info: tendsto_of_tendsto_of_tendsto_of_le_of_le.{u, v} {α : Type u} {β : Type v}
  [ts : TopologicalSpace α] [Preorder α] [OrderTopology α] {f g h : β → α} {b : Filter β} {a : α}
  (hg : Filter.Tendsto g b (nhds a)) (hh : Filter.Tendsto h b (nhds a)) (hgf : g ≤ f)
  (hfh : f ≤ h) : Filter.Tendsto f b (nhds a)
-/
#guard_msgs (whitespace := lax) in
#check tendsto_of_tendsto_of_tendsto_of_le_of_le
```

The damped alternating sequence 1, −1/2, 1/3, … of 35-02 lies between `-recip n` and `recip n` (`damped_between`, in the same file), and both bounds tend to 0:

```lean
theorem damped_tendsto : Tendsto damped atTop (nhds 0) := by
  have hup : Tendsto recip atTop (nhds 0) := tendsto_one_div_add_atTop_nhds_zero_nat -- @at z1
  have hlow : Tendsto (fun n => -recip n) atTop (nhds (-0)) := hup.neg -- @at z2
  rw [neg_zero] at hlow -- @at z3
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le hlow hup
    (fun n => (damped_between n).1) (fun n => (damped_between n).2) -- @at z4
```

`hup.neg` is the negation law {{name Filter.Tendsto.neg}}, which names the limit `-0`; `neg_zero` rewrites it to 0. The cards of the remaining names are in the note below.

:::deeper Cards for limits by composition
At ℝ: {{name Filter.Tendsto.neg}}: if `f` tends to `y`, then `-f n` tends to `-y`. {{name add_zero}}: `a + 0 = a`. {{name neg_zero}}: `-0 = 0`. {{name neg_div}}: `-b / a = -(b / a)`, used in `damped_between` on the odd indices. {{name funext}}: two functions that agree at every input are equal.

```lean
/--
info: Filter.Tendsto.neg.{u_1, u_2} {G : Type u_1} {α : Type u_2} [TopologicalSpace G] [Neg G]
  [ContinuousNeg G] {f : α → G} {l : Filter α} {y : G} (h : Filter.Tendsto f l (nhds y))
  : Filter.Tendsto (fun x => -f x) l (nhds (-y))
-/
#guard_msgs (whitespace := lax) in
#check Filter.Tendsto.neg
```

```lean
/--
info: funext.{u, v} {α : Sort u} {β : α → Sort v} {f g : (x : α) → β x}
  (h : ∀ (x : α), f x = g x) : f = g
-/
#guard_msgs (whitespace := lax) in
#check funext
```

```lean
/-- info: add_zero.{u_2} {M : Type u_2} [AddZeroClass M] (a : M) : a + 0 = a -/
#guard_msgs (whitespace := lax) in
#check add_zero
```

```lean
/-- info: neg_zero.{u_1} {G : Type u_1} [NegZeroClass G] : -0 = 0 -/
#guard_msgs (whitespace := lax) in
#check neg_zero
```

```lean
/--
info: neg_div.{u_1} {R : Type u_1} [DivisionMonoid R] [HasDistribNeg R] (a b : R) :
  -b / a = -(b / a)
-/
#guard_msgs (whitespace := lax) in
#check neg_div
```
:::

:::paper
**The bridge.** Let a be a sequence of reals and L a real number. By `Metric.tendsto_atTop`, a tends to L in Mathlib's sense exactly when for every ε > 0 there is an N such that dist(a n, L) < ε for every n ≥ N. On ℝ, dist(x, y) = |x − y|. Substituting, this is: for every ε > 0 there is an N such that |a n − L| < ε for every n ≥ N, which is the definition of TendsTo a L, word for word. So each statement implies the other.
:::

:::not-proved
The bridge is about sequences of real numbers indexed by ℕ with the distance |x − y|. Mathlib's `Tendsto` is far more general, with filters on any type, and nothing here says that `TendsTo` captures those other limits. The proof trusts Mathlib's proofs of `Metric.tendsto_atTop` and `Real.dist_eq`, and the borrowed facts trust Mathlib's proofs of theirs. Axioms of `examples/Bridge.lean`: {{fact 35-limits/examples/Bridge axioms}}.
:::

:::from-code
Read `Tendsto f l₁ l₂` as one interface with many implementations. Each filter is a direction of approach: `atTop` on ℕ for sequences, `nhds x` for a point, `atTop` on ℝ for infinity. A law proved once against the interface, such as the sum law, holds for every implementation. The payoff shows in the Warm-up: 35-01's whole ε–N proof of `TendsTo recip 0` becomes a one-line proof that reuses a library theorem through the bridge. `filter_upwards` is the interface's combinator: it merges two "eventually" facts without ever computing a threshold.
:::

:::from-math
Filters are due to Henri Cartan (1937) and were made central by Bourbaki's *General Topology*. Mathlib states nearly every limit as `Tendsto f l₁ l₂`, with `l₁` and `l₂` filters, and builds sequences, function limits, one-sided limits and limits at infinity from it by choosing `l₁` and `l₂`. The bridge you proved is the special case of `Metric.tendsto_atTop` for ℝ, where the metric is |x − y|.
:::

## IN YOUR EDITOR

Open `math/chapters/35-limits/examples/SumByFilters.lean` and put the cursor at the end of the `filter_upwards` line (line {{fact 35-limits/examples/SumByFilters#f3 line}}). The Infoview shows:

:::state 35-limits/examples/SumByFilters@f3 after

One index `n`, and both facts about it: `h₁` for `a`, `h₂` for `b`. The hypotheses `ha` and `hb` above them still say "eventually"; `filter_upwards` combined two instances of them. Move the cursor one line up: the goal still starts with `∀ᶠ`.

Then check this lesson's items from the repository root:

```sh
./prove check 35-04
```

Each exercise reports starter state until you fill its gaps; the read-the-state item reports which questions have no answer yet. To check the worked proof on its own, run `./prove check math/chapters/35-limits/examples/SumByFilters.lean`. You should see:

:::expected 35-limits/examples/SumByFilters

## PRACTICE

**Warm-up** (`35-04-ex1`): get `TendsTo recip 0` from Mathlib's fact and the bridge, without choosing a threshold.

**Core** (`35-04-ex2`): prove the difference law for Mathlib's `Tendsto`, combining two "eventually" facts with `filter_upwards`.

**Read the proof state** (`35-04-st`, off the clock): read the state that `intro h ε hε` leaves in the first direction of the bridge, a state this page does not show.

:::exercises

## EXPLAIN IT

Open `math/chapters/35-limits/NOTES.md` (run `./prove notes 35` first if it does not exist yet) and answer the three prompts under 35-04, about the bridge `tendsTo_iff_tendsto`:

1. What I proved, and why the statement says what I meant.
2. Which hypothesis or definition, if changed, breaks it.
3. What this proof does not establish.

Compare your answers with "35-04 check your explanation" in `math/chapters/35-limits/HINTS.md`.

## CARDS

```card
id: 35-04-a
q: What does `∀ᶠ n in atTop, P n` say, and which tactic combines two such facts?
a: P n holds for every n from some index on. `filter_upwards [h1, h2] with n hp hq` combines two of them: one index `n` and both facts at it.
```

```card
id: 35-04-b
q: With `h : Tendsto a atTop (nhds L)`, the proof writes `h ε hε` and Lean says: {{output 35-limits/demos/FilterNotEpsilon lean}} An assistant summarises: "h is not a function, so it cannot be applied to anything." Is the summary accurate?
a: No. `h` can be applied, but its first argument is a proof that a set is a neighbourhood of L, not a real number. Restate `h` with `rw [Metric.tendsto_atTop] at h` first, or use the bridge.
```
