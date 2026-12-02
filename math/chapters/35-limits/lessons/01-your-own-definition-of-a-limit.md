---
id: 35-01
title: Your own definition of a limit
minutes: 45
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 35-limits/examples/RecipLimit
figures: [I3508, I14, I110]
recall: [06-05-a, 31-02-a, 06-03-b]
skills: [intent, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back, and today uses all three. The first asks which names a witness may depend on ({{lesson 06-05}}): a limit proof is that rule with real numbers in it. The second asks what the cast arrow `↑` is ({{lesson 31-02}}): this lesson moves an inequality from ℕ to ℝ and back. The third asks how to open a proof of an `∃` ({{lesson 06-03}}): the key step of today's proof opens one.

## COMMIT

The chapter opens with two definitions of "the sequence `a` tends to the limit `L`". Lean accepts both:

```lean
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε
def TendsTo' (a : ℕ → ℝ) (L : ℝ) : Prop := ∃ N, ∀ ε > 0, ∀ n ≥ N, |a n - L| < ε
-- Does 1 / (n + 1) tend to 0 under each definition?
```

`ε` is read "epsilon" and typed `\epsilon`; it stands for a tolerance. `|a n - L|` is read "the absolute value of `a n` minus `L`": the distance between the term `a n` and `L`.

```commit
id: a
kind: choice
prompt: The chapter opens with two definitions: `TendsTo` (∀ ε > 0, ∃ N, …) and `TendsTo'` (∃ N, ∀ ε > 0, …). Take `a n = 1 / (n + 1)` and `L = 0`. Which hold?
choice: x | Both: the terms shrink toward 0, so in either order a late enough `N` works. | misc=M18
choice: y | Only `TendsTo'`: its one `N` serves every `ε`, which is the stronger promise, and shrinking terms keep it. | misc=one-threshold-for-all
choice: z | Neither: no term equals 0. | misc=limit-must-be-reached
choice: w | Only `TendsTo`. | correct
feedback: x | The terms do shrink, and that is enough for `TendsTo`, where `N` is chosen after `ε`. In `TendsTo'` the order is reversed: one `N` is chosen first, before any `ε` exists, and must serve every `ε` at once. A late `N` is still one fixed index, and some tolerance is smaller than the term there.
feedback: y | It is the stronger promise, and that makes it harder to keep, not easier. `TendsTo'` asks one threshold to work for every tolerance, even for a tolerance equal to the term at the threshold, 1/(N + 1): that term is not strictly below it. The reciprocal sequence cannot keep that promise.
feedback: w | Right. For each tolerance there is a threshold, so `TendsTo` holds. No single threshold serves every tolerance, so `TendsTo'` fails. Both claims are proved in this lesson's files.
feedback: z | No term equals 0, and no term has to. The definition asks only that the terms come within every tolerance of 0 and stay there. A limit is a target the terms approach; it need not be one of them.
```

The second prediction is about one Lean term.

```commit
id: b
kind: choice
prompt: What is the term at n = 1 of `fun n : ℕ => ((1 / (n + 1) : ℕ) : ℝ)`?
choice: x | 1/2 | misc=M53
choice: y | 1 | misc=off-by-one-index
choice: z | 0 | correct
choice: w | It depends on the cast. | misc=M53
feedback: x | The ascription `: ℕ` makes `1 / (n + 1)` a division in ℕ, where division rounds down ({{lesson 31-01}}): at n = 1 it is `1 / 2`, which is `0`. The cast is a function from ℕ to ℝ, and it acts on what it is given, so it returns the real number `0`. Nothing is left to show as 1/2.
feedback: y | Indices start at 0, so at n = 1 the expression is `1 / (1 + 1)`, which is `1 / 2` before any rounding; the first term, 1/1, has index 0. Then the division happens in ℕ, because of the ascription `: ℕ`, and rounds `1 / 2` down to `0`.
feedback: z | Right. The ascription `: ℕ` makes the division a natural-number division, which rounds down ({{lesson 31-01}}), so `1 / 2` is `0`, and the cast turns that `0` into the real `0`. The reveal shows Lean's own output for this sequence.
feedback: w | The cast is fixed by the term: it sits outside the parentheses, after the division. So the division happens in ℕ, where `1 / 2` rounds down to `0` ({{lesson 31-01}}), and the cast turns `0` into the real `0`. A different term, with the cast on `n` before dividing, would give 1/2; that is a different sequence.
```

## LAB

:::lab proof-theater model=35-limits/examples/RecipLimit caption="What you're looking at: the proof that 1/(n + 1) tends to 0 under TendsTo, one tactic at a time, with Lean's own context and goal after each step."
Step through the proof. Watch when `ε` enters the context and when `N` does: which comes first? Then, for each later step, name the hypothesis it uses.
:::

:::reveal a
Only `TendsTo` holds. `examples/RecipLimit.lean` proves `TendsTo recip 0`, where `recip` is the reciprocal sequence 1, 1/2, 1/3, …. `examples/SwappedFails.lean` proves that the swapped claim is false:

```lean
theorem recip_not_tendsTo' : ¬ TendsTo' recip 0 := by
  rintro ⟨N, hN⟩ -- @at w1
  have h := hN (1 / ((N : ℝ) + 1)) (by positivity) N (le_refl N) -- @at w2
  rw [recip, sub_zero, abs_of_pos (by positivity)] at h -- @at w3
  exact lt_irrefl _ h -- @at w4
```

REASON's note "Why no threshold works" reads this proof line by line.
:::

:::misconception M18 src=math/chapters/35-limits/demos/EpsilonNotYetChosen.lean
Quantifier order changes the statement. In `TendsTo'` the threshold comes first, so when you choose it, no tolerance exists yet. `demos/EpsilonNotYetChosen.lean` starts a proof of `TendsTo' recip 0` the way the paper proof of a limit starts, "take `N` above `1 / ε`", and Lean rejects that first line: the name `ε` is unknown there, because nothing has introduced it. Read in its order, `TendsTo'` asks for one threshold that serves every tolerance at once. Only a sequence whose terms are equal to `L` from some index on can meet it.
:::

:::reveal b
0. `demos/WhereTheCastGoes.lean` asks Lean where the cast goes in the two ways of writing the sequence:

```lean
/-- info: fun n => 1 / (↑n + 1) : ℕ → ℝ -/
#guard_msgs in
#check fun n : ℕ => (1 / (n + 1) : ℝ)

/-- info: fun n => ↑(1 / (n + 1)) : ℕ → ℝ -/
#guard_msgs in
#check fun n : ℕ => ((1 / (n + 1) : ℕ) : ℝ)
```

In the first, the cast `↑` (read "cast") sits on `n`, and the division happens in ℝ. In the second, it sits outside the whole division, which happened in ℕ. Lean cannot compute with real numbers, so the demo runs the ℕ version and a copy in the rationals ℚ, which behave like ℝ here:

```lean
/-- info: [1, 0, 0, 0, 0, 0] -/
#guard_msgs in
#eval (List.range 6).map (fun n : ℕ => 1 / (n + 1))

/-- info: [1, 1 / 2, 1 / 3, 1 / 4, 1 / 5, 1 / 6] -/
#guard_msgs in
#eval (List.range 6).map (fun n : ℕ => (1 : ℚ) / (n + 1))
```

The ℕ version is 1, 0, 0, 0, …. Here is the trap. The same demo proves that this sequence tends to 0:

```lean
/-- Division in `ℕ` first, then the cast: the sequence `1, 0, 0, …`. It tends to 0. -/
theorem floored_tendsTo_zero : TendsTo (fun n : ℕ => ((1 / (n + 1) : ℕ) : ℝ)) 0 := by
```

Lean checked it, and it is true. It is a theorem about the wrong sequence.
:::

:::misconception M53 src=math/chapters/35-limits/demos/WhereTheCastGoes.lean
The arrow `↑` is a function, not decoration. `↑(1 / (n + 1))` applies it to a natural number that division has already rounded down; `1 / (↑n + 1)` applies it to `n` and then divides in ℝ. They are different terms that describe different sequences, and a proof about one says nothing about the other.
:::

:::figure I3508 caption="What you're looking at: the two terms as trees. Left, the cast sits on the leaf n and the division is real. Right, the cast sits at the root, above a division in ℕ that rounds 1/2 down to 0." misread="the cast arrow can move freely through a term"

:::misconception M9 src=math/chapters/35-limits/demos/WhereTheCastGoes.lean
Numerals have types from the moment Lean elaborates them. The ascription `: ℕ` in `((1 / (n + 1) : ℕ) : ℝ)` makes `1`, `n + 1` and the division natural-number ones. This chapter writes `(n : ℝ)` inside its definitions, so the cast sits where you can see it: `recip n` is `1 / ((n : ℝ) + 1)`.
:::

## REASON

### Reading the definition

:::deeper Why write a definition Mathlib already has?
The textbook definition is readable: each quantifier is a move you can see, and a proof shows each choice. {{lesson 35-04}} proves that Mathlib's definition says the same thing for sequences of reals, so nothing proved here is wasted.
:::

If you picked "both: in either order a late enough N works", you read the two definitions as one sentence with its words shuffled. They are two statements, and Lean holds them apart. The reason is in how each one is read, symbol by symbol. Here is the chapter's definition, from the worked file:

```lean
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε
```

- `a : ℕ → ℝ` is the sequence: a function from indices to real numbers. `a n` is the term with index `n`, and indices start at 0.
- `: Prop` says that `TendsTo a L` is a statement. It is not a Boolean that Lean computes; it is a claim that you prove.
- `∀ ε > 0, …` is read "for every ε greater than 0". It is short for `∀ ε, ε > 0 → …`, so `intro ε hε` gives you two names: the tolerance and the fact that it is positive.
- `∃ N, …` is read "there is an `N`": a sealed box holding a threshold and a proof about it ({{lesson 06-03}}). Lean infers that `N` is a natural number, since it is compared with an index.
- `∀ n ≥ N, …` is read "for every `n` greater than or equal to `N`": every index from `N` on.
- `|a n - L| < ε`: the distance between `a n` and `L` is below the tolerance. `|x|` is read "the absolute value of x" and is Mathlib's notation for `abs x`. Lean prints it with bars; in your own proof lines you write `abs x`, the function the bars stand for (see PRACTICE). The reason is plain: the course reads `abs` as an ordinary function, so the grader can check which functions your proof uses.

:::familiar math
On paper: for every ε > 0 there is an N ∈ ℕ such that |aₙ − L| < ε for all n ≥ N. The Lean line is that sentence in the same order, with the index written as an argument, `a n`, instead of a subscript.
:::

:::figure I110 caption="What you're looking at: a sequence drawn as dots, a band of half-width ε around L, and a threshold N from which every dot stays inside the band. In the last frame the band narrows, and N moves right." misread='"eventually" means "at the end"'

Before `N`, anything goes: the definition asks nothing of the early terms. A smaller tolerance usually needs a later threshold, which is why `N` may depend on `ε`.

The band is the same statement without bars. At ℝ this card reads: `|a - b| < c` exactly when `a - b < c` and `b - a < c`. With `a n` for `a` and `L` for `b`, that is `L - ε < a n < L + ε`, the band of the figure. Later proofs use it to turn a distance into two inequalities that `linarith` can add:

```lean
/--
info: abs_sub_lt_iff.{u_1} {G : Type u_1} [AddCommGroup G] [LinearOrder G]
  [IsOrderedAddMonoid G] {a b c : G} : |a - b| < c ↔ a - b < c ∧ b - a < c
-/
#guard_msgs (whitespace := lax) in
#check abs_sub_lt_iff
```

How to read a card, here and in every later lesson: ignore the `.{u_1}` after the name and the `#guard_msgs` line under the docstring. The square brackets list requirements on the type `G`, such as "it has an order"; Lean checks them for ℝ, so you can read the card at ℝ.

### The proof, move by move

The reciprocal sequence is a named definition:

```lean
noncomputable def recip (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)
```

`noncomputable` marks a definition you reason about and never run: Lean has no code for real division ({{lesson 31-01}}, {{lesson 32-04}}). The whole proof:

```lean
theorem recip_tendsTo_zero : TendsTo recip 0 := by
  intro ε hε -- @at s1
  obtain ⟨N, hN⟩ := exists_nat_gt (1 / ε) -- @at s2
  use N -- @at s3
  intro n hn -- @at s4
  have hn' : (N : ℝ) ≤ n := by exact_mod_cast hn -- @at s5
  rw [recip, sub_zero, abs_of_pos (by positivity)] -- @at s6
  rw [one_div_lt (by positivity) hε] -- @at s7
  linarith -- @at s8
```

**The tolerance arrives.** `intro ε hε` is the sceptic's move: someone names a tolerance, and all you know about it is that it is positive.

:::state 35-limits/examples/RecipLimit@s1 after

**Find a threshold.** Work backward on paper: 1/(n + 1) < ε holds when n + 1 > 1/ε. So any threshold above 1/ε will do. A natural number above a given real number always exists, and Mathlib proves it. At ℝ the card says: for every real number `x` there is a natural number `n` with `x < ↑n`. This is the *Archimedean property*:

```lean
/--
info: exists_nat_gt.{u_1} {R : Type u_1} [Semiring R] [PartialOrder R] [IsStrictOrderedRing R]
  [Archimedean R] (x : R) : ∃ n, x < ↑n
-/
#guard_msgs (whitespace := lax) in
#check exists_nat_gt
```

`R` is any type that meets the requirements in square brackets, and ℝ is one ({{lesson 30-04}}). Its conclusion is an `∃`, a box, so the proof opens it:

:::state 35-limits/examples/RecipLimit@s2 after

`hN : 1 / ε < ↑N` is the promise about `N`, with `↑N` the real number that `N` casts to. Handing the box itself to `use` fails, and Lean says why:

:::read-the-error 35-limits/demos/UseTheBox
- Lean reports the error on the `use` line, line {{fact 35-limits/demos/UseTheBox first_error_line}}, and the message names the term you handed to `use`, `exists_nat_gt (1 / ε)`.
- "has type `∃ n, 1 / ε < ↑n` of sort `Prop`": what you handed over is a proof of a proposition. "expected to have type `ℕ` of sort `Type`": `use` wanted the threshold, a natural number, which is data.
- The cause: a proof that some natural number exceeds `1 / ε` is not that number (M16). The second message shows Lean's recovery: it put the placeholder `sorry` where `N` belongs and went on with the goal `∀ n ≥ sorry, …`.
- The fix: open the box first with `obtain ⟨N, hN⟩ := exists_nat_gt (1 / ε)`, then `use N`.
:::

**Commit, then take the index.** `use N` answers the `∃` with `N`, and `intro n hn` is the sceptic's second move: any index from `N` on.

:::state 35-limits/examples/RecipLimit@s4 after

**Move the comparison into ℝ.** `hn : n ≥ N` compares natural numbers, while `hN` speaks about `↑N`, a real number. To Lean they are about different objects, and the arithmetic tactics will not combine them. The cast preserves order (`Nat.cast_le`, in "Cards for this lesson"), and `have hn' : (N : ℝ) ≤ n := by exact_mod_cast hn` applies facts of this kind for you ({{lesson 31-02}}): `hn'` says the same thing as `hn`, about `↑N` and `↑n`.

**Unfold and simplify.** `rw [recip, sub_zero, abs_of_pos (by positivity)]` makes three rewrites. `recip` unfolds the definition. `sub_zero` removes the `- 0`. `abs_of_pos` drops the bars once `positivity` ({{lesson 31-03}}) proves that `1 / (↑n + 1)` is positive. At ℝ it reads: the absolute value of a positive number is the number itself:

```lean
/--
info: abs_of_pos.{u_1} {α : Type u_1} [Lattice α] [AddGroup α] {a : α} [AddLeftMono α]
  (h : 0 < a) : |a| = a
-/
#guard_msgs (whitespace := lax) in
#check abs_of_pos
```

**Flip the fraction.** At ℝ this card reads: for positive `a` and `b`, `1 / a < b` and `1 / b < a` are the same statement:

```lean
/--
info: one_div_lt.{u_1} {α : Type u_1} [Semifield α] [PartialOrder α] [PosMulReflectLT α]
  {a b : α} (ha : 0 < a) (hb : 0 < b) : 1 / a < b ↔ 1 / b < a
-/
#guard_msgs (whitespace := lax) in
#check one_div_lt
```

After that rewrite, the goal sits next to the two facts that prove it:

:::state 35-limits/examples/RecipLimit@s7 after

**Close.** `linarith` ({{lesson 31-03}}) chains `1 / ε < ↑N ≤ ↑n < ↑n + 1`. It treats `1 / ε`, `↑N` and `↑n` as *atoms*: unknown numbers whose insides it does not read.

### Who chooses what

The context records the order of the moves: `ε` and `hε` first, then `N` and `hN`, then `n` and `hn`. That is figure I14 again:

:::figure I14 caption="What you're looking at: the two quantifier orders of 06-05 as rows of choices. In TendsTo the tolerance ε plays the role of n and the threshold N the role of m: N may be written in terms of ε." misread="swapping quantifiers is harmless"

The rule in its box applies as it did in {{lesson 06-05}}: a witness may depend only on names chosen before it. `N` was chosen from `1 / ε`, and `ε` came first, so that is allowed. In `TendsTo'`, no `ε` exists when `N` is chosen.

:::fold Write something before opening: the threshold may not depend on the index n. What would go wrong if N could be chosen after n?
Then for each index `n` you could choose `N = n + 1`. The condition "`n ≥ N` implies the term is within `ε`" would then hold vacuously: `n ≥ n + 1` never holds, so nothing is asked of the term. Every sequence would tend to every number. The definition puts `∃ N` before `∀ n` so that one threshold covers every later index.
:::

:::deeper Why no threshold works
`hN` proves a `∀ ε > 0, …`, so it is a function: `hN (1 / ((N : ℝ) + 1)) (by positivity) N (le_refl N)` hands it a tolerance, the proof that the tolerance is positive, an index, and the proof that the index is at least `N` (`le_refl N`: every number is at least itself), and gets back the promise at that index. Read it as a test of a promise. Someone hands over a threshold `N` and claims it serves every tolerance. Test it with the tolerance 1/(N + 1), at the index `N` itself. The term there is 1/(N + 1): equal to the tolerance, not below it. After the rewrite, `h` says that a number is below itself, and `lt_irrefl` says that no number is (its card is in the note "Cards for this lesson"). Since `N` was anybody's threshold, no threshold works.
:::

### Two limits of one shape

:::two-handed math name="the reciprocal sequence"
The paper proof that 1/(n + 1) tends to 0 has one idea: given ε, choose N above 1/ε. Then for n ≥ N, n + 1 > 1/ε, so 1/(n + 1) < ε. The Lean proof adds two things that paper leaves implicit: the fact that such an N exists, by name, and the step from n ≥ N in ℕ to the same comparison in ℝ.
:::

:::two-handed code name="the latency spike settles"
A service records one slow request of 1000 ms, then only requests of 120 ms. The running mean after `n + 1` readings is:

```lean
noncomputable def spikeMean (n : ℕ) : ℝ := (1000 + 120 * (n : ℝ)) / ((n : ℝ) + 1)
```

Does it settle at 120 ms? Its distance above 120 is `880 / (n + 1)`, which `spikeMean_sub` states and proves by `field_simp` ({{lesson 31-04}}) and `ring`:

```lean
theorem spikeMean_sub (n : ℕ) : spikeMean n - 120 = 880 / ((n : ℝ) + 1) := by
```

The limit proof `spikeMean_tendsTo` then makes the same moves with a threshold above 880/ε; the note after this pair prints it.

:::

:::deeper The latency spike's limit proof
It clears the fraction with `div_lt_iff₀`, once in the goal and once in `hN`. At ℝ this card reads: when `c` is positive, `b / c < a` exactly when `b < a * c`:

```lean
/--
info: div_lt_iff₀.{u_3} {G₀ : Type u_3} [GroupWithZero G₀] [PartialOrder G₀]
  [MulPosReflectLT G₀] {a b c : G₀} (hc : 0 < c) : b / c < a ↔ b < a * c
-/
#guard_msgs (whitespace := lax) in
#check div_lt_iff₀
```

```lean
theorem spikeMean_tendsTo : TendsTo spikeMean 120 := by
  intro ε hε -- @at k1
  obtain ⟨N, hN⟩ := exists_nat_gt (880 / ε) -- @at k2
  use N -- @at k3
  intro n hn -- @at k4
  have hn' : (N : ℝ) ≤ n := by exact_mod_cast hn -- @at k5
  rw [spikeMean_sub, abs_of_pos (by positivity), div_lt_iff₀ (by positivity)] -- @at k6
  rw [div_lt_iff₀ hε] at hN -- @at k7
  nlinarith -- @at k8
```
:::

:::deeper Some threshold, not the smallest
A proof needs some threshold, not the smallest. For the reciprocal sequence and ε = 1/100, the first index whose term is below the tolerance is {{fact 35-limits/demos/FirstTerms#hundredth eval}}, and the proof takes whatever `N` the Archimedean property supplies. For the latency spike and ε = 1 ms, the proof asks for any `N` above 880; `demos/FirstTerms.lean` computes the first index at which the mean is within 1 ms of 120: {{fact 35-limits/demos/FirstTerms#spike1 eval}}.
:::

In the latency spike, after both rewrites, what is left multiplies two unknowns, `ε` and `↑n`:

:::state 35-limits/examples/SpikeSettles@k7 after

`linarith` reads `ε * (↑n + 1)` as an atom and cannot use `hn'` inside it. `nlinarith` ({{lesson 31-04}}) also multiplies pairs of hypotheses, here `hε` and `hn'`, and finds the chain.

:::deeper Cards for this lesson. Which facts did the two proofs use without a card above?
`sub_zero` removes `- 0`; `Nat.cast_le` says the cast keeps `≤` (what `exact_mod_cast` used); `le_refl` and `lt_irrefl` close the swapped proof in reveal a. At ℝ: `a - 0 = a`; `↑m ≤ ↑n` exactly when `m ≤ n`; every number is at most itself; no number is below itself.

```lean
/--
info: sub_zero.{u_3} {G : Type u_3} [SubNegZeroMonoid G] (a : G) : a - 0 = a
-/
#guard_msgs (whitespace := lax) in
#check sub_zero
```

```lean
/--
info: Nat.cast_le.{u_1} {α : Type u_1} [AddMonoidWithOne α] [PartialOrder α] [AddLeftMono α]
  [ZeroLEOneClass α] [CharZero α] {m n : ℕ} : ↑m ≤ ↑n ↔ m ≤ n
-/
#guard_msgs (whitespace := lax) in
#check Nat.cast_le
```

```lean
/--
info: le_refl.{u_1} {α : Type u_1} [Preorder α] (a : α) : a ≤ a
-/
#guard_msgs (whitespace := lax) in
#check le_refl
```

```lean
/--
info: lt_irrefl.{u_1} {α : Type u_1} [Preorder α] (a : α) : ¬a < a
-/
#guard_msgs (whitespace := lax) in
#check lt_irrefl
```
:::

:::paper
Let ε > 0. By the Archimedean property, choose a natural number N with N > 1/ε. Let n ≥ N. Then n + 1 > n ≥ N > 1/ε, and since ε and n + 1 are positive, 1/(n + 1) < ε. The term 1/(n + 1) is positive, so |1/(n + 1) − 0| = 1/(n + 1) < ε. Since ε was arbitrary, 1/(n + 1) tends to 0.
:::

:::not-proved
`recip_tendsTo_zero` is about Mathlib's real numbers, exact by construction. It says nothing about `Float` arithmetic ({{lesson 31-01}}), where 1/(n + 1) is rounded. It trusts Mathlib's proof of the Archimedean property. Above all, it trusts your definition: the swapped `TendsTo'` elaborates too, and means something else, so a green check on a theorem about `TendsTo` is only as good as your reading of `TendsTo`. Axioms: {{fact 35-limits/examples/RecipLimit axioms}}.
:::

:::from-code
Read `TendsTo` as a contract with an order of moves. For every tolerance a client names, you must name a warm-up index, after which every reading is within tolerance. Your index may depend on the tolerance, as a function's result depends on its argument; it may not depend on the reading's index, which the client picks after you answer. `TendsTo'` is the contract "one warm-up index for every tolerance", which only readings that become exactly constant can keep.
:::

:::from-math
Mathlib does not define limits this way: `Filter.Tendsto` is stated with filters, and {{lesson 35-04}} proves your definition equivalent to it. The card for `exists_nat_gt` shows a general `R` with an `[Archimedean R]` bracket. Mathlib proves the instance for ℝ from its construction of the reals, and the proof here relies on that instance. Your `TendsTo` fixes the indices to ℕ and the values to ℝ, which is all this chapter needs.
:::

## IN YOUR EDITOR

Open `math/chapters/35-limits/examples/RecipLimit.lean` and put the cursor at the end of the `use N` line, line {{fact 35-limits/examples/RecipLimit#s3 line}}. The Infoview shows:

:::state 35-limits/examples/RecipLimit@s3 after

The goal is tagged `case h`: `use` filled the threshold of the `∃`, and `h` is Lean's name for the part left over, the claim about every `n ≥ N`. Move the cursor to the line before and compare: the `∃ N` is still there. Then check this lesson's exercises from the repository root:

```sh
./prove check 35-01
```

To check the worked file on its own, run `./prove check math/chapters/35-limits/examples/RecipLimit.lean`. You should see:

:::expected 35-limits/examples/RecipLimit

## PRACTICE

**Warm-up** (`35-01-ex1`): the sequence 2, 1, 2/3, 1/2, … tends to 0. Check first whether the worked threshold still works.

**Core** (`35-01-ex2`): from a blank proof, show that `(2n + 1)/(n + 3)` tends to 2. Choosing the threshold is your job.

**Read the proof state** (`35-01-st`, off the clock): a teammate changed one number in the worked proof and could not finish. Find the line, and an index where the last goal fails.

In your own proof lines write `abs x`, the function the bars stand for; the supplied statements write the bars, and the grader refuses them in your lines.

:::exercises

## EXPLAIN IT

Open `math/chapters/35-limits/NOTES.md` (run `./prove notes 35` first if it does not exist yet) and answer the three prompts under 35-01, about the Core exercise `35-01-ex2`:

1. What I proved, and why the statement says what I meant.
2. Which hypothesis or definition, if changed, breaks it.
3. What this proof does not establish.

Compare your answers with "35-01 check your explanation" in `math/chapters/35-limits/HINTS.md`.

## CARDS

```card
id: 35-01-a
q: In `∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε`, which names may `N` depend on?
a: On `ε` (and on `a` and `L`, fixed before). Not on `n`, which is chosen after `N`.
```

```card
id: 35-01-b
q: Why does `use exists_nat_gt (1 / ε)` fail, and what is the fix?
a: It is a proof that some natural number exceeds `1 / ε`, not the number. Open it first: `obtain ⟨N, hN⟩ := exists_nat_gt (1 / ε)`, then `use N`.
```
