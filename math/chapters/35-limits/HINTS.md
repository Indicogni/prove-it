<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 35 · Limits and continuity

Four hints for every exercise, the review, both AI items and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words, often as the paper sentence it formalizes.
- **Hint 2** names the shape of the goal (a `∀ ε > 0`, an `∃ N`, an absolute value, a theorem's hypothesis) and the move or the library fact that handles it. The facts are the `#check` cards of `demos/LimitCards.lean`, one section per lesson.
- **Hint 3** gives the first line, the choice of `N` or `δ`, or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

Each lesson also has a "check your explanation" section: a good answer and a weak answer to the three EXPLAIN IT prompts in `NOTES.md`, and why the weak one is weak. The gate has a rubric for its paper item. You grade your own notes; nobody else does. Write yours before you read these.

## 35-00 · Limits on paper, from zero

### 35-00-ex1 hint 1
Three questions, each about one sequence. The first asks you to find one term. The second asks for a threshold: the first index from which every later term of the running mean is close to 120 ms. The third asks whether the alternating sequence ever settles near 1.

### 35-00-ex1 hint 2
Indices start at 0, so the term with index n is the formula with n put in: the first term has index 0. For the running mean, use the form the lesson derived, 120 plus 880/(n + 1): "within 10 ms of 120 ms" is the inequality 880/(n + 1) < 10. For the alternating sequence, a threshold must work for every index after it, odd ones included.

### 35-00-ex1 hint 3
Multiply 880/(N + 1) < 10 by N + 1, which is positive, to get a bound on N + 1, and keep the inequality strict. Check your answer and the index before it: at the index before, the mean should be exactly 130 ms or more. For the alternating sequence, write down the term at an odd index and its distance from 1.

### 35-00-ex1 hint 4
The answers and the reasoning are in `math/solutions/chapters/35-limits/exercises/00-ex1-read-the-tables/` (`ANSWERS.toml` and `EXPLAIN.md`). The LAB table in the lesson shows the first terms of all three sequences.

### 35-00-ex2 hint 1
Each of the first three questions asks whether a sentence is true of a sequence. Play the sentence as a game: the sceptic makes the "for every" moves, you make the "there is" moves, in order from left to right. The sentence is true when you can win however the sceptic plays.

### 35-00-ex2 hint 2
In the tolerance-first sentence, you choose N after seeing ε. In the threshold-first sentence, you choose N first, and the sceptic then picks ε knowing your N. For the alternating sequence, try a small tolerance and ask whether one band can hold both values that keep coming back. For the least upper bound, ask which numbers are upper bounds at all, then take the least.

### 35-00-ex2 hint 3
Threshold first, reciprocal sequence: whatever N you commit to, the sceptic can name ε = 1/(N + 1) and look at the index N. Threshold first, constant sequence: every distance is 0. Alternating sequence: take ε = 1/2, as the lesson does. Climbing sequence: the term with index n is 1/(n + 1) below 1.

### 35-00-ex2 hint 4
The answers and the reasoning are in `math/solutions/chapters/35-limits/exercises/00-ex2-which-order/` (`ANSWERS.toml` and `EXPLAIN.md`). Figure I3501 in the lesson shows the climbing sequence and its least upper bound.

### 35-00-st hint 1
Two files to read and not to change: the definition as Lean prints it, and a proof that stops early. The questions ask who chooses what, in which order, and for which tolerances the claim the stopped proof is left with is false.

### 35-00-st hint 2
Read the printed definition from left to right. Each `∀` or `∃` introduces one name, and a name may depend only on the names introduced before it. In the stopped proof, the state at the end of `intro n hn` shows what Lean knows: an ε with `hε : ε > 0`, an index n with `hn : n ≥ 100`, and the claim still to prove.

### 35-00-st hint 3
The first quantifier of `TendsTo` is `∀ ε > 0`. For the last question, put n = 100 into the claim: the term with index 100 of the reciprocal sequence is 1/(100 + 1). The claim says that term is below ε. For which ε is it not below ε, and which of those is the largest?

### 35-00-st hint 4
The answers and the reasoning are in `math/solutions/chapters/35-limits/exercises/00-st-read-the-definition/` (`ANSWERS.toml` and `EXPLAIN.md`). The lesson's IN YOUR EDITOR section shows the same state.

### 35-00 check your explanation
**The paper item: your blanks.** The reciprocal proof's blanks are 1/ε, then ε. The alternating proof's blanks are a tolerance ε with 0 < ε ≤ 1, the same ε twice, and 2ε (with ε = 1: 1, 1, 1 and 2). Your proof is right if each sentence follows from the ones before it. In the first proof, N must be chosen after ε and may use it; in the second, N is handed to you by the assumption, and the argument must work for any N. A proof that fixes N to a number, or that picks the even and odd indices before N is known, has the order wrong.

**A good answer, about the paper proof that the reciprocal sequence tends to 0:**

- *What I proved, and why the statement says what I meant:* "For every tolerance ε > 0 I found a threshold, any natural number N above 1/ε, from which every term 1/(n + 1) is below ε, and so within ε of 0. The statement says what I meant by 'tends to 0' because the threshold comes after the tolerance and the terms must stay inside the band at every index from N on, not only at one index."
- *Which hypothesis or definition, if changed, breaks it:* "Swap the quantifiers so N comes first, and the statement becomes false for this sequence: the sceptic picks ε = 1/(N + 1). Drop ε > 0, and ε = 0 makes it false, since no term is below 0. Change < to ≤ and it stays true, but the threshold for ε = 1/100 moves one index earlier. Take away the Archimedean property, and nothing says a natural number above 1/ε exists."
- *What this proof does not establish:* "It is a paper proof, checked only by me. It assumes the Archimedean property and the algebra of reciprocals without proof, and it is about the paper definition, not yet about the Lean definition `TendsTo`; 35-01 proves the Lean version."

**A weak answer:** "1/(n + 1) gets closer and closer to 0, so it tends to 0. I checked ε = 1/10, 1/100 and 1/1000 and found N each time."

**Why it is weak:** "closer and closer" is also true of 2, 3/2, 4/3, …, which tends to 1, so it proves nothing about the limit. Three tolerances are three games, not every game: the definition asks for a rule that turns every ε into an N, and the weak answer never states one. It also says nothing about what is assumed.

## 35-01 · Your own definition of a limit

### 35-01-ex1 hint 1
Every term of 2, 1, 2/3, 1/2, … is twice the matching term of 1, 1/2, 1/3, …. So the terms still come within any tolerance of 0 and stay there, from some index on, but a little later. Check first whether the worked threshold is late enough.

### 35-01-ex1 hint 2
Work backward: `2 / (n + 1) < ε` holds once `n + 1` is above `2 / ε`. So the threshold must be a natural number above `2 / ε`, and `exists_nat_gt` gives one; a number above `1 / ε` is not always enough. After the rewrites, `div_lt_iff₀` clears a fraction: in the goal with `(by positivity)`, and in the hypothesis about `N` with `hε`.

### 35-01-ex1 hint 3
`intro ε hε`, `obtain ⟨N, hN⟩ := exists_nat_gt (2 / ε)`, `use N`, `intro n hn` and `have hn' : (N : ℝ) ≤ n := by exact_mod_cast hn`. Then `rw [twoOver, sub_zero, abs_of_pos (by positivity), div_lt_iff₀ (by positivity)]` and `rw [div_lt_iff₀ hε] at hN`. The goal multiplies `ε` by `↑n`, two unknowns, so close it with `nlinarith`, as in the latency spike.

### 35-01-ex1 hint 4
The full solution is `math/solutions/chapters/35-limits/exercises/01-ex1-twice-the-reciprocal/TwiceReciprocal.lean`; `spikeMean_tendsTo` in `examples/SpikeSettles.lean` has the same shape with 880 in place of 2.

### 35-01-ex2 hint 1
The terms 1/3, 3/4, 1, 7/6, … climb toward 2 and never reach it. For a tolerance ε, find how far out you must go so that every later term is within ε of 2. Before any Lean: how far is the term with index n from 2, as one fraction?

### 35-01-ex2 hint 2
Do the algebra first: `2 - (2n + 1)/(n + 3)` is a single fraction with numerator 5. State that as a helper lemma about `fracSeq n` in the `helpers` region and prove it with `field_simp` and `ring`. Then work backward from that fraction being below `ε` to a threshold, as in the latency spike: `exists_nat_gt` gives the threshold, and `div_lt_iff₀` clears the fractions. `abs_sub_lt_iff` (card in 35-01) splits the distance into two inequalities.

### 35-01-ex2 hint 3
Helper: `theorem fracSeq_gap (n : ℕ) : 2 - fracSeq n = 5 / ((n : ℝ) + 3)`. Main proof: `obtain ⟨N, hN⟩ := exists_nat_gt (5 / ε)`, `use N`, `intro n hn`, the cast `hn'`, then `have hsmall : 5 / ((n : ℝ) + 3) < ε` (clear the fractions and use `nlinarith`). With `fracSeq_gap n` and the positivity of `5 / (↑n + 3)` in the context, `rw [abs_sub_lt_iff]`, `constructor` and `linarith` close both halves.

### 35-01-ex2 hint 4
The full solution is `math/solutions/chapters/35-limits/exercises/01-ex2-pick-the-threshold/PickTheThreshold.lean`; `spikeMean_tendsTo` in `examples/SpikeSettles.lean` has the same shape, with the distance lemma `spikeMean_sub` supplied there.

### 35-01-st hint 1
The teammate's statement is the worked one: the reciprocal sequence tends to 0. Their proof makes the same moves, and one number differs. Find it, and see what it does to the last goal.

### 35-01-st hint 2
Put the attempt and `examples/RecipLimit.lean` side by side, anchor by anchor. The first context that differs shows the step. Then read the goal at `a7` and the hypothesis about `N`: does that hypothesis say anything about `1 / ε`?

### 35-01-st hint 3
At `a2` the threshold comes from `exists_nat_gt ε`, so `hN` bounds `ε`, not `1 / ε`. For the index: with `ε = 1/2`, `1 / ε` is 2, so the goal at `a7` reads `2 < ↑n + 1`; try the smallest `n` with `n ≥ 1`.

### 35-01-st hint 4
The answers are in `math/solutions/chapters/35-limits/exercises/01-st-the-wrong-tolerance/ANSWERS.toml`, and the model answer in `EXPLAIN.md` beside it.

### 35-01 check your explanation
**A good answer, for 35-01-ex2 (pick the threshold):**

- *What I proved, and why the statement says what I meant:* "The sequence `(2n + 1)/(n + 3)` tends to 2 in the sense of `TendsTo`: for every positive tolerance there is an index from which every term is within that tolerance of 2. `fracSeq` divides in ℝ after casting `n`, so it is the sequence 1/3, 3/4, 1, …, not a rounded one."
- *Which hypothesis or definition, if changed, breaks it:* "Swap `∃ N` and `∀ ε > 0` in the definition and the statement is false: no single threshold serves every tolerance. Put the cast outside the division, `(((2 * n + 1) / (n + 3) : ℕ) : ℝ)`, and the statement is about the sequence 0, 0, 1, 1, 1, …, which tends to 1, not to 2: a different sequence from the one I meant."
- *What this proof does not establish:* "Anything about floating-point computation of these terms, or how fast they approach 2 beyond the threshold `5 / ε`. It trusts Mathlib's Archimedean property and my reading of `TendsTo`."

**A weak answer:** "I proved the limit is 2 by choosing N = 5/ε." `5 / ε` is a real number, not an index, and the proof chose a natural number above it; the 5 came from the algebra of the distance, which the answer does not mention; and it says nothing about the definition, its quantifier order or the cast, which is what the statement depends on.

## 35-02 · Limit laws by hand

### 35-02-ex1 hint 1
The sequence 6, 5, 14/3, … is the constant 4 plus twice the reciprocal sequence, and twice something that tends to 0 tends to 0. So the whole tends to 4 + 0. Show it with the laws the file supplies, not with a new ε.

### 35-02-ex1 hint 2
The goal is a `TendsTo` of a sum, so the last law to apply is the sum law, `tendsTo_add`. Each of its two hypotheses is another law: the constant law for `4` and the scalar law for `2 * recip n`, fed with `recip_tendsTo_zero`. The laws produce a limit written in their own shape; `convert … using 1` lets you use a proof whose limit is written differently, and leaves the difference as an equation.

### 35-02-ex1 hint 3
`convert tendsTo_add (tendsTo_const 4) (tendsTo_const_mul 2 recip_tendsTo_zero) using 1`. One goal is left, an equation between two ways of writing the limit; an algebra tactic from lesson 31-03 closes it.

### 35-02-ex1 hint 4
The full solution is `math/solutions/chapters/35-limits/exercises/02-ex1-assemble-a-limit/AssembleALimit.lean`; `ratSeq_tendsTo` in `examples/Assembled.lean` has the same shape with one law fewer.

### 35-02-ex2 hint 1
"Eventually between" is "from some index on, at every index after it, `b n` is at least `a n` and at most `c n`". Write that sentence with the quantifiers in its order, as `TendsTo` writes "from some index on". Then the squeeze: if `a n` and `c n` are both within ε of `L` and `b n` lies between them, `b n` is within ε of `L` too.

### 35-02-ex2 hint 2
The statement is an `∃ N, ∀ n ≥ N, …` with a conjunction at the end. A test theorem that says it holds starts with `use` and a threshold (`holds_late` needs one late enough); one that says it fails starts with `intro h` and `obtain ⟨N, hN⟩ := h`, then looks at the index `N` itself. In the squeeze, open `hb` for its threshold, ask `ha` and `hc` for `ε` itself (nothing is added up), and take an index past all three thresholds with `max`. `abs_sub_lt_iff` turns each distance into two inequalities.

### 35-02-ex2 hint 3
Statement: `∃ N, ∀ n ≥ N, a n ≤ b n ∧ b n ≤ c n`. Squeeze: `intro ε hε`, `obtain ⟨N, hN⟩ := hb`, the two `obtain`s for `a` and `c`, then `use max N (max N₁ N₂)`, `intro n hn` and two `max_le_iff.mp` splits. Then `obtain ⟨ha₁, ha₂⟩ := abs_sub_lt_iff.mp (hN₁ n hn₁)`, the same for `c`, and `obtain ⟨hl, hr⟩ := hN n hn₀`. Finish with `rw [abs_sub_lt_iff]`, `constructor`, and `linarith` on each goal. The goals of the test theorems show `(fun _ => 0) n`; `change` restates them without the `fun`, and `norm_num at h₁` refutes `2 ≤ 1`.

### 35-02-ex2 hint 4
The full solution is `math/solutions/chapters/35-limits/exercises/02-ex2-the-squeeze/Squeeze.lean`. The squeeze's first half is the first half of `tendsTo_add` in `examples/SumLaw.lean`, with `ε` in place of `ε / 2` and one threshold more.

### 35-02-st hint 1
The teammate proves the sum law and asks each sequence for the whole tolerance. Their proof ends with a `sorry`. Read what the context promises at that point, and compare it with what the goal asks.

### 35-02-st hint 2
Print the state at the `sorry` line: its "before" is where the proof stops. The line after `⊢` is the goal; the `rw [e]` before it has rewritten the distance there, so it no longer shows `fun`. The two steps that ask a sequence for a tolerance are the two `obtain` lines that apply `ha` and `hb`.

### 35-02-st hint 3
For the example, the left side of the goal is the size of `(a n - A) + (b n - B)`. Put in the two errors, add, then take the size. Compare the result with `ε = 1`: the two promises hold, and the goal does not.

### 35-02-st hint 4
The answers are in `math/solutions/chapters/35-limits/exercises/02-st-over-budget/ANSWERS.toml`, and the model answer in `EXPLAIN.md` beside it.

### 35-02 check your explanation
**A good answer, for 35-02-ex2 (the squeeze):**

- *What I proved, and why the statement says what I meant:* "My `EventuallyBetween b a c` says that from some index on, `a n ≤ b n ≤ c n`; the test theorems show it accepts a sequence that is between only from index 3 on and rejects one that is never between. If `b` is eventually between `a` and `c`, and both tend to the same `L` in the sense of `TendsTo`, then `b` tends to `L`: past all three thresholds, `L - ε < a n ≤ b n ≤ c n < L + ε`. The witness shows the hypotheses can all hold with a middle sequence that is not constant."
- *Which hypothesis or definition, if changed, breaks it:* "If `a` and `c` had different limits, `b` could jump between them forever and have no limit. If my statement said 'at some index' instead of 'from some index on', the squeeze would be false: `b` could leave the band forever after. With the threshold `N₁` alone, `c`'s promise is not yet in force at the indices before `N₂`."
- *What this proof does not establish:* "Anything about Mathlib's `Filter.Tendsto`: the theorem is about my `TendsTo` until lesson 35-04 connects them. It says nothing about how fast `b` approaches `L`, and it trusts Mathlib's facts about absolute values and `max`."

**A weak answer:** "I proved the squeeze theorem using ε/2 and max." The squeeze does not need `ε / 2`, since nothing is added up; the answer also names no hypothesis and says nothing about why the shared limit matters, which is what the statement depends on.

## 35-03 · Uniqueness and boundedness

### 35-03-ex1 hint 1
On paper: suppose the counting sequence 0, 1, 2, … tends to some real number `L`. Then from some index on every term is within 1 of `L`, so below `L + 1`. But the terms grow past every real number. Find a term that is both past the threshold and above `L + 1`.

### 35-03-ex1 hint 2
The goal `¬ TendsTo counting L` is an arrow into `False`: start with `intro h`. `h` is a `∀ ε > 0, …`, so give it a tolerance and a proof that it is positive, then take the threshold apart with `obtain`. The Archimedean property `exists_nat_gt` (card in 35-01) gives a natural number above `L + 1`. An index past two numbers is `max` of them (cards `le_max_left`, `le_max_right` in 35-02).

### 35-03-ex1 hint 3
After `intro h`, write `obtain ⟨N, hN⟩ := h 1 (by norm_num)` and `obtain ⟨M, hM⟩ := exists_nat_gt (L + 1)`. Then use the promise at `max N M` with `le_max_left N M`, and name the supplied fact `have h₂ := counting_max_ge N M`. `rw [abs_sub_lt_iff] at …` turns the promise into two inequalities, and `linarith` finishes from the first.

### 35-03-ex1 hint 4
The full solution is `math/solutions/chapters/35-limits/exercises/03-ex1-counting-has-no-limit/CountingNoLimit.lean`.

### 35-03-ex2 hint 1
"Bounded" is "one number is at least the size of every term". Write that sentence with the quantifiers in its order: the number first, then every index. Then the theorem: from some index `N` on, every term is within 1 of `L`, so its size is at most `|L| + 1`; the terms before `N` are finitely many and have a bound `C` of their own; the larger of the two bounds every term.

### 35-03-ex2 hint 2
The statement is an `∃ C, ∀ n, …`. A test theorem that says it holds starts with `use` and a bound (`abs c`, or 1 for the alternating sequence, where `by_cases` on `n % 2 = 0` and `simp [alt, h]` evaluate the term). One that says it fails starts with `intro h` and `obtain ⟨C, hC⟩ := h`, then finds a term past `C` with `exists_nat_gt`. In `bounded_of_tendsTo`, get the tail's threshold from `h` with the tolerance 1 and the head's bound from `prefix_bounded a N`, then split on `n ≥ N` with `by_cases`. The reverse triangle inequality `abs_sub_abs_le_abs_sub` links `|a n|`, `|L|` and `|a n - L|`.

### 35-03-ex2 hint 3
Statement: `∃ C, ∀ n, abs (a n) ≤ C`. Theorem: `obtain ⟨N, hN⟩ := h 1 (by norm_num)`, `obtain ⟨C, hC⟩ := prefix_bounded a N`, then `use max C (abs L + 1)`. In each case, name the facts with `have` (for example `have h₂ := abs_sub_abs_le_abs_sub (a n) L` and `have h₃ := le_max_right C (abs L + 1)`) and finish with `linarith`. In the head case, `hC n` needs `n < N`, which `omega` proves from `hn : ¬n ≥ N`. For `kills_below`, `abs_neg` removes the minus sign before `abs_of_nonneg`. With this statement, `bounds_every_term` is `exact h`: the statement already says it.

### 35-03-ex2 hint 4
The full solution is `math/solutions/chapters/35-limits/exercises/03-ex2-bound-the-head-too/BoundTheHead.lean`. Compare it with `demos/TailOnly.lean`: the same tail case, and a head case that the demo never reached.

### 35-03-ex3 hint 1
On paper: if every term from some index on is within `ε / 2` of `L`, then any two such terms are within `ε` of each other, because you can go from one to the other through `L`.

### 35-03-ex3 hint 2
The goal starts `∀ ε > 0, ∃ N, …`: introduce `ε`, then choose `N` from what `h` gives you, then introduce `m` and `n` with their hypotheses. Ask `h` for `ε / 2` (`half_pos`, card in 35-02). The triangle inequality through a middle point is `abs_sub_le` (card in 35-03); `abs_sub_comm` turns a distance around.

### 35-03-ex3 hint 3
`intro ε hε`, `obtain ⟨N, hN⟩ := h (ε / 2) (half_pos hε)`, `use N`, `intro m hm n hn`. Then `have tri := abs_sub_le (a m) L (a n)` and rewrite its `|L - a n|` with `abs_sub_comm L (a n)`, so that it matches the promise at `n`.

### 35-03-ex3 hint 4
The full solution is `math/solutions/chapters/35-limits/exercises/03-ex3-convergent-is-cauchy/ConvergentIsCauchy.lean`.

### 35-03-st hint 1
`by_cases hn : n ≥ N` splits the proof into two goals, one where the index is past the threshold and one where it is not. Which of the two does the demo's bullet handle? For the sequence 100, 0, 0, …, list the sizes of the first few terms and compare each with `|L| + 1`.

### 35-03-st hint 2
Read the error in `./prove check math/chapters/35-limits/demos/TailOnly.lean`: the line under `unsolved goals` names the case. For the sequence, `L = 0`, so `|L| + 1` is 1.

### 35-03-st hint 3
The case left is the one with `hn : ¬n ≥ N`. Only one term of the sequence has size above 1, and a bound for every term must be at least that size.

### 35-03-st hint 4
The answers, with the reasons, are in `math/solutions/chapters/35-limits/exercises/03-st-which-terms-are-left/EXPLAIN.md`.

### 35-03 check your explanation
**A good answer, for 35-03-ex2 (bound the head too):**

- *What I proved, and why the statement says what I meant:* "My `Bounded a` says one `C` bounds `|a n|` for every index `n`, the first terms included, which is what 'bounded' means; the test theorems show it rejects a sequence bounded on one side only. If `a` tends to `L`, then `Bounded a`. The proof bounds the tail by `|L| + 1` and the head by `prefix_bounded`, and takes the larger."
- *Which hypothesis or definition, if changed, breaks it:* "Without `h`, the counting sequence is a counterexample. If `TendsTo` put `∃ N` after `∀ n`, the threshold could depend on the index, and the tail bound would mean nothing. If the statement said `∀ n ≥ N`, it would prove only the tail."
- *What this proof does not establish:* "That a bounded sequence has a limit (the alternating sequence is bounded and has none); the smallest bound; anything about Mathlib's `Filter.Tendsto` before lesson 35-04."

**A weak answer:**

- *What I proved:* "That convergent sequences are bounded."
- *Which hypothesis, if changed, breaks it:* "The proof would fail."
- *What this proof does not establish:* "Nothing, it is proved."

**Why the weak one is weak:** it repeats the theorem's name instead of reading its statement, so it never notices that the head and the tail need separate bounds; it names no hypothesis and no counterexample; and "nothing" ignores the converse, which is false, and the gap between the chapter's definition and Mathlib's.

## 35-04 · Mathlib's limits

### 35-04-ex1 hint 1
You already know the reciprocal sequence tends to 0; {{lesson 35-01}} proved it by choosing a threshold. Mathlib knows it too, for its own definition. The task is to move that fact across to the chapter's definition.

### 35-04-ex1 hint 2
The bridge `tendsTo_iff_tendsto recip 0` is an `↔` with your `TendsTo recip 0` on the left and Mathlib's `Tendsto recip atTop (nhds 0)` on the right. `.mpr` turns a proof of the right side into a proof of the left (lesson 05-04). Mathlib's fact is the card `tendsto_one_div_add_atTop_nhds_zero_nat`; its sequence is `fun n => 1 / (↑n + 1)`, which is `recip` once `recip` is unfolded.

### 35-04-ex1 hint 3
One term after `:=`, with no `by` and no `exact`: `(tendsTo_iff_tendsto recip 0).mpr tendsto_one_div_add_atTop_nhds_zero_nat`. If Lean reports that a typeclass problem is stuck, you handed Mathlib's fact to your goal directly: your goal is not a `Tendsto` goal, so Lean cannot even tell which number type the fact is about. If it reports a mismatch between `Tendsto …` and `TendsTo recip 0`, you crossed the bridge in the wrong direction.

### 35-04-ex1 hint 4
The full solution is `math/solutions/chapters/35-limits/exercises/04-ex1-borrow-the-library/BorrowTheLibrary.lean`. `tendsTo_unique` in `examples/Bridge.lean` borrows a theorem the same way, with `.mp`.

### 35-04-ex2 hint 1
If `a n` is eventually close to `A` and `b n` is eventually close to `B`, then eventually both are close at once, and then `a n - b n` is close to `A - B`. The proof is the LAB's sum law with one sign changed.

### 35-04-ex2 hint 2
Restate everything with `Metric.tendsto_nhds` (`rw [Metric.tendsto_nhds] at *`), so each limit reads "for every ε > 0, eventually the distance is below ε". Take a tolerance with `intro`, and pass each hypothesis, asked for half of it with `half_pos`, straight to `filter_upwards [ha (ε / 2) (half_pos hε), hb (ε / 2) (half_pos hε)] with n h₁ h₂`. The grader refuses an eventually-fact stated first with `have h1 : ∀ᶠ n in atTop, …`, so write the direct form. Then `Real.dist_eq` turns distances into absolute values.

### 35-04-ex2 hint 3
After the rewrite to absolute values, show `a n - b n - (A - B) = (a n - A) - (b n - B)` by `ring` and rewrite with it. The difference of two errors is at most the sum of their sizes: the card `abs_sub` gives that inequality, and `linarith [abs_sub (a n - A) (b n - B)]` adds the two halves. If `linarith` fails with the whole ε in each hypothesis, the halves are missing: two errors below ε each can add up to almost 2ε.

### 35-04-ex2 hint 4
The full solution is `math/solutions/chapters/35-limits/exercises/04-ex2-difference-with-filters/DifferenceWithFilters.lean`. It is `tendsto_add'` of `examples/SumByFilters.lean` with `abs_sub` in place of `abs_add_le`.

### 35-04-st hint 1
The words `intro h ε hε` introduce whatever the goal starts with. In `Bridge.lean`, two lines run before the `intro`: one restates Mathlib's side, and `constructor` splits the `↔` into two directions. Which direction is the proof in at `b3`, and what does that direction assume?

### 35-04-st hint 2
`constructor` on an `↔` leaves two goals, one per direction, each with a case tag on its first line. The first direction assumes the left side of the `↔` and proves the right side, so `h` is the left side.

### 35-04-st hint 3
Run `./prove goals math/chapters/35-limits/examples/Bridge.lean:28` and read the "after" state: the line that starts with `case`, and the lines that start with `h` and `hε`.

### 35-04-st hint 4
The answers and the reasoning are in `math/solutions/chapters/35-limits/exercises/04-st-what-intro-introduced/` (`ANSWERS.toml` and `EXPLAIN.md`).

### 35-04 check your explanation
**A good answer, about the bridge `tendsTo_iff_tendsto`:**

- *What I proved, and why the statement says what I meant:* "For every sequence of reals `a` and every real `L`, the chapter's `TendsTo a L` holds exactly when Mathlib's `Tendsto a atTop (nhds L)` holds. It says what I meant, that the two definitions agree, because it is an `↔` for every `a` and `L`, with no extra hypothesis. After `Metric.tendsto_atTop` the two sides differ only in `dist (a n) L` against `|a n - L|`, and `Real.dist_eq` says those are equal."
- *Which hypothesis or definition, if changed, breaks it:* "If `TendsTo` used `≤ ε` instead of `< ε`, the two sides would still agree, but this proof would not go through: `Metric.tendsto_atTop` has `<`. If I swapped the quantifiers in `TendsTo` (the swapped definition `TendsTo'`), the bridge would be false: the reciprocal sequence satisfies Mathlib's definition and not the swapped one. If the values were not real numbers, `Real.dist_eq` would not apply."
- *What this proof does not establish:* "It covers sequences of reals indexed by ℕ only, not Mathlib's limits along other filters or in other spaces. It trusts Mathlib's proofs of `Metric.tendsto_atTop` and `Real.dist_eq`, and the axioms they use."

**A weak answer:** "`TendsTo` and `Tendsto` are the same thing, Mathlib writes it with filters, so they say the same thing."

**Why it is weak:** they are different definitions, as the `intro` on a `Tendsto` goal shows (a set, not a tolerance), so "the same thing" is a claim that needs the proof: `Metric.tendsto_atTop` restates Mathlib's side before anything matches. The answer also names no hypothesis that matters and says nothing about what the bridge leaves out.

## 35-05 · Continuity and big theorems as tools

### 35-05-ex1 hint 1
The line `t ↦ 3 * t + 1` moves every distance by a factor of 3. So if `y` is close enough to `x`, the values `3 * y + 1` and `3 * x + 1` are within any tolerance of each other. Show that with the chapter's definition `ContAt`.

### 35-05-ex1 hint 2
The goal `ContAt (fun t => 3 * t + 1) x` unfolds to `∀ ε > 0, ∃ δ > 0, …`: take the tolerance, then name a window, then prove two things, that the window is positive and that it works. `∃ δ > 0, P` is an `∃` of a pair, so after `use` the goal is a conjunction and `constructor` splits it. The worked proof `sq_contAt_one` in `examples/ContinuityByHand.lean` has this shape.

### 35-05-ex1 hint 3
Start with `intro ε hε`, then `use ε / 3` and `constructor`; `positivity` closes the first goal. In the second, after `intro y hy`, write `change abs (3 * y + 1 - (3 * x + 1)) < ε`, show that the difference is `3 * (y - x)` with `ring`, and rewrite with it, `abs_mul` and `abs_of_pos`. `linarith` finishes from `hy`.

### 35-05-ex1 hint 4
The full solution is `math/solutions/chapters/35-limits/exercises/05-ex1-a-line-is-continuous/LineContinuous.lean`. Compare its window with the worked proof's: which one mentions the point?

### 35-05-ex2 hint 1
Two statements about the rising sequence `0, 1, 4/3, 3/2, …`. First: some number is at least every term. Second: the least such number is 2. Monotone convergence connects them: a sequence that never goes down and has an upper bound tends to its least upper bound.

### 35-05-ex2 hint 2
`BddAbove s` means "`s` has an upper bound": a number, together with a proof that every member of `s` is below it. The lesson unfolds it on the reciprocal sequence: name the bound with `refine ⟨…, ?_⟩`, then take an arbitrary value with `rintro _ ⟨n, rfl⟩`. Here the bound is a different number, and the term is a fraction whose numerator grows too, so clear the denominator before comparing. For the second statement, use the tool `tendsto_atTop_ciSup`: its two hypotheses are `rise_mono` and the first statement. Its conclusion and the bridge applied to `rise_tendsTo_two` are two limits of one sequence, and lesson 35-04's card `tendsto_nhds_unique` says they are equal.

### 35-05-ex2 hint 3
For `rise_bdd`: `refine ⟨2, ?_⟩`, then `rintro _ ⟨n, rfl⟩` takes a value in the form `rise n`. `rw [rise, div_le_iff₀ (by positivity)]` turns `2 * ↑n / (↑n + 1) ≤ 2` into a comparison without division (`div_le_iff₀`, the `≤` twin of the `div_lt_iff₀` card in 35-01), which `linarith` closes. For `rise_sup`: `exact tendsto_nhds_unique (tendsto_atTop_ciSup rise_mono rise_bdd) …`, where the gap is the bridge's forward direction, `.mp`, applied to `rise_tendsTo_two`.

### 35-05-ex2 hint 4
The full solution is `math/solutions/chapters/35-limits/exercises/05-ex2-discharge-the-hypotheses/DischargeTheHypotheses.lean`. Without `rise_bdd` the tool gives no limit: try deleting it from the application and read Lean's complaint.

### 35-05-st hint 1
The theorem's conclusion is about a `⊆` and the cubic's goal is an `∃`. `apply` matched them and left some goals. The questions ask what those goals and their context say, exactly as Lean prints them.

### 35-05-st hint 2
Print the state at line 30 and read the "after" part: each goal starts with a `case` line, then its context, then `⊢`. The context holds what the proof had already named before the `apply`.

### 35-05-st hint 3
`apply` does not compute `f 1` or `f 2`: they appear as written, with the function put in. `constructor` splits a membership in `Set.Icc` into its two inequalities without computing them either; print the state at line 33.

### 35-05-st hint 4
The answers are in `math/solutions/chapters/35-limits/exercises/05-st-what-apply-asked-for/ANSWERS.toml`, and the model answer in `EXPLAIN.md` beside it. The lesson shows the same kind of state for the square root of 2, in IN YOUR EDITOR.

### 35-05 check your explanation
**A good answer, for 35-05-ex2 (discharge the hypotheses):**

- *What I proved, and why the statement says what I meant:* "The rising sequence is bounded above, by 2, and its least upper bound `⨆ n, rise n` is exactly 2. I got the second from Mathlib's monotone convergence theorem, after proving both its hypotheses, and from uniqueness of limits: the sequence tends to its supremum and to 2. The statement says what I meant because `⨆` is Mathlib's least upper bound of the values, and `rise` divides in ℝ after casting `n`."
- *Which hypothesis or definition, if changed, breaks it:* "Without `rise_bdd` the tool does not apply: a sequence that never goes down but is unbounded, like the counting sequence, has no limit. Without monotonicity the tool does not apply either. If `rise` were defined with the division in ℕ, the theorem would still hold, but about the sequence 0, 1, 1, 1, …, whose least upper bound is 1: not the sequence I meant, and `rise_sup` would be false."
- *What this proof does not establish:* "That 2 is a term of the sequence: it is not, the supremum is not attained. It says nothing about how fast the terms approach 2, and it trusts Mathlib's proofs of monotone convergence and of uniqueness of limits, which rest on the completeness of ℝ."

**A weak answer:** "The terms get closer and closer to 2, so the supremum is 2." "Closer and closer to 2" is also true of 4, 3, 8/3, 5/2, …, which come down toward 2 and whose least upper bound is 4: getting closer to a number does not make it the least upper bound. The answer does not say which hypotheses the theorem needed, that each was proved, or why the supremum and the limit are the same number.

## Review and AI items

### 35-review hint 1
The pull request says it proves the sum law for three sequences. Does it? Read Lean's message in `./prove check 35-review` slowly: which argument does it name, which type does that argument have, and which type was expected?

### 35-review hint 2
One of the two types mentions `Near`. Unfold it: `Near x A ε` is a statement about a distance and a tolerance, and the tolerance in it is not `ε` itself. Compare it with what `near_add` returns. How much of the tolerance has each step spent?

### 35-review hint 3
`Near` gives each number half the tolerance, which is the right share for two numbers, not for three. Ask `all_near` for a smaller tolerance, so that the first `near_add` returns a fact that is itself a `Near … ε`; then the third number is within less than it needs, and one `unfold Near` and `linarith` turn its fact into the `Near … ε` that the second `near_add` asks for.

### 35-review hint 4
The fixed proof is in `math/solutions/chapters/35-limits/review/ThreeSum.lean`, and the model review comment is `REVIEW-ANSWER.md` beside it.

### 35-ai1 hint 1
The question is whether the flag 1, -1, 1, … settles at 1. Before reading the assistant's proof, answer it yourself from the definition: from some tick on, is the flag always within a small tolerance of 1?

### 35-ai1 hint 2
Put the assistant's statement under `TendsTo alt 1` unfolded and compare the order of `∀ n` and `∃ N`. In the assistant's version `N` is chosen after `n`; look at what the proof chooses, and at the condition `n ≥ N` for that choice. A statement whose condition is never met holds for every sequence.

### 35-ai1 hint 3
For the true slot, start with `intro h` and `obtain ⟨N, hN⟩ := h 1 one_pos`. Evaluate at the odd index `2 * N + 1` with `have h₁ := hN (2 * N + 1) (by omega)`, show `alt (2 * N + 1) = -1` with `unfold alt` and `simp [Nat.add_mod]`, then rewrite with that fact and `abs_sub_lt_iff` and finish with `linarith`.

### 35-ai1 hint 4
The verdict and the evidence are in `math/solutions/chapters/35-limits/ai/1-n-depends-on-n/ANSWER.md`; the solved file is `FlagContract.lean` beside it.

### 35-ai2 hint 1
The spec: for every tolerance there is a threshold from which every term is within the tolerance of `L`. Read the assistant's definition in the same words, in its own order. Is it the same sentence?

### 35-ai2 hint 2
The assistant's definition starts with `∃ N`, so a proof about it starts by choosing a threshold (`use`) or, in a refutation, by opening one (`rintro ⟨N, hN⟩`); only then comes the tolerance. Lesson 35-01 asks the same question of the hook's swapped definition, for the reciprocal sequence. Which test theorem needs a threshold that depends on the tolerance?

### 35-ai2 hint 3
For `assistant_misses_recip`: `rintro ⟨N, hN⟩`, then `have h := hN (1 / ((N : ℝ) + 1)) (by positivity) N (le_refl N)`, rewrite `h` with `recip`, `sub_zero` and `abs_of_pos (by positivity)`, and close with `exact lt_irrefl _ h`. For your own `Conv`, write the tolerance first: `∀ ε > 0, ∃ N, ∀ n ≥ N, abs (a n - L) < ε`. For `kills_recip_quarter`, refute a wrong limit as the gate's hint 2 shows: a tolerance below the gap, here 1/8, and an index past both the threshold `N` and the point where the terms drop to 1/8, such as `N + 7`.

### 35-ai2 hint 4
The verdict and the evidence are in `math/solutions/chapters/35-limits/ai/2-exists-before-forall/ANSWER.md`; the solved file is `SettleContract.lean` beside it.

## Gate 35 and its twin

### 35-gate hint 1
Write the requirement's sentence as a game first: the sceptic names a positive tolerance, you name an index, and then every later term must be within the tolerance of `L`. Your definition is that sentence with its quantifiers in that order. Then each kill is a question you can answer on paper before you write any Lean.

### 35-gate hint 2
The quantifiers come in the order of lesson 35-01's `TendsTo`: tolerance, then threshold, then index. Write the distance `abs (a n - L)`; Lean prints it back with bars. The `holds_` theorems start `intro ε hε` and need a threshold (`exists_nat_gt` for `threeOver`); the `kills_` theorems start `intro h` and ask `h` for one tolerance that no threshold can meet. To refute a wrong numeric limit, as in `kills_wrong_limit`, choose the tolerance below the gap between the wrong limit and where the terms end up (the terms of `threeOver` end near 0, far below 1), then take an index past both the threshold `h` returns and a cutoff from which the terms are near their true limit, such as `N + 6`; at that index the promise and the term disagree. `bridge` starts with `rw [Metric.tendsto_atTop]` and `constructor`, and `Real.dist_eq` turns `dist` into `abs`. `sum_law` is lesson 35-02's ε/2 argument with `max N₁ N₂`.

### 35-gate hint 3
One definition that passes: `∀ ε > 0, ∃ N : ℕ, ∀ n ≥ N, abs (a n - L) ≤ ε` (or `< ε`). Tolerances that work: for `holds_three`, a threshold above `3 / ε`; for `holds_const`, any threshold, since every distance is 0; for `kills_alt`, tolerance 1/2 at the indices `2 * N` and `2 * N + 1` (with `≤` in your definition, tolerance 1 is not enough); for `kills_counting`, tolerance 1 at an index past both `N` and `L + 1`; for `kills_wrong_limit`, tolerance 1/2 at index `N + 6`; for `necessary`, tolerance 1/2, because a distance at most 1/2 is less than 1 (`linarith`). If you wrote `≤`, one direction of `bridge` asks your definition for `ε / 2`, because Mathlib's side wants a strict `<`.

### 35-gate hint 4
The reference solution is `math/solutions/chapters/35-limits/gate/OwnLimit.lean`. Opening this hint marks the gate "passed with help"; mastery needs one pass without hints 3 and 4, on the gate or the twin.

### 35-gate-twin hint 1
The same game, with an input `x` in place of an index: the sceptic names a positive tolerance, you name a real number `M`, and every input `x ≥ M` must have `f x` within the tolerance of `L`. Answer each kill on paper first: where is the decay curve small, and why do the ramp and the sawtooth never stay in one band?

### 35-gate-twin hint 2
The definition is the gate's, with a real number `M` in place of the index `N` and an input `x ≥ M` in place of `n ≥ N`. For the product law, write `f x * g x - A * B` as `f x * (g x - B) + B * (f x - A)`, bound `abs (f x)` by `abs A + 1` once `f x` is within 1 of `A` (`abs_sub_abs_le_abs_sub`), and ask `g` for a tolerance divided by that bound. `abs_mul` and `abs_add_le` split the two pieces.

### 35-gate-twin hint 3
One definition that passes: `∀ ε > 0, ∃ M : ℝ, ∀ x ≥ M, abs (f x - L) ≤ ε` (or `< ε`). Choices that work: for `holds_decay`, `M = max 1 (1 / ε)`; for `kills_ramp`, tolerance 1 at `max M (L + 2)`; for `kills_wave`, tolerance 1/8 at the integer `Int.ceil M` and at `Int.ceil M + 1 / 2`, where the wave is 0 and 1/2; for `kills_wrong_limit`, tolerance 1/2 at `max M 2`, where the decay curve is at most 1/5; for `necessary`, tolerance 1/2; for `product_law`, ask `f` for `min 1 (ε / (2 * (abs B + 1)))` and `g` for `ε / (2 * (abs A + 1))`, then add the two halves.

### 35-gate-twin hint 4
The reference solution is `math/solutions/chapters/35-limits/gate/twin/OwnLimitAtInfinity.lean`. Opening this hint marks the twin "passed with help".

### 35-gate paper rubric
Give yourself one point for each line your proof meets.

- **Names the tolerance.** It asks the definition for a tolerance that is a positive number built from `L`, and says it is positive because `L > 0`. With the requirement's "at most", `L/2` gives only `a n ≥ L/2`; a smaller tolerance such as `L/4` gives the strict inequality. A proof that uses `L/2` and ends with `>` has a gap at the last step.
- **Uses the threshold.** It names the index `N` the definition returns and says the inequality holds for every `n ≥ N`, not for one `n`.
- **States the chain.** From `|a n - L| ≤ L/4` it derives `-L/4 ≤ a n - L`, then `a n ≥ L - L/4 = 3L/4`, then `3L/4 > L/2` because `L > 0`, one step per line, each step named (the meaning of `|x| ≤ c` as `-c ≤ x ≤ c`; adding `L`; comparing fractions of a positive number).
- **Says why ε must be positive.** For question 2: with `L ≤ 0` the tolerance `L/4` is not positive, the definition gives nothing, and the claim is false anyway (a sequence converging to 0 can have negative terms). The step that used `L > 0` is the choice of tolerance.
- **Question 3.** "At most" gives `≥`; "less than" would give `>` directly with `L/2`.
- **Question 4.** An example such as `1 - 2 / (n + 1)`, whose term with index 0 is -1, converging to 1. With the tolerance 1/4, `|a n - 1| = 2 / (n + 1) ≤ 1/4` once `n ≥ 7`, so the proof guarantees terms above 1/2 from index 7 on; any index your tolerance justifies is a correct answer. The terms are in fact above 1/2 from index 4 on: a proof finds some threshold, not the first one, and says nothing before it.

A weak answer says "the terms get close to `L`, and `L` is positive, so they are positive". It names no tolerance and no index, and "close" without a number proves nothing about `L/2`.

### 35-gate-twin paper rubric
Give yourself one point for each line your proof meets.

- **Names the tolerance and what comes back.** Tolerance 1, and a real number `M` such that `|f x - A| ≤ 1` for every `x ≥ M`.
- **Names `K`.** `K = |A| + 1`.
- **States the chain.** `|f x| = |(f x - A) + A| ≤ |f x - A| + |A| ≤ 1 + |A|`, naming the triangle inequality (`abs_add_le`; or its form `|x| - |y| ≤ |x - y|`, `abs_sub_abs_le_abs_sub`).
- **Question 2.** The piece `f x * (g x - B)` needs the bound: its size is `|f x| · |g x - B|`, and a small second factor makes the product small only if the first factor cannot grow without bound.
- **Question 3.** For example `f x = 1 / x` for `x > 0` and `f x = -x` for `x ≤ 0` (or any function that is unbounded on the negative reals and converges to 0 at infinity): the claim speaks only about `x ≥ M`.
- **Question 4.** A sequence has finitely many terms before the threshold, and finitely many numbers have a largest size (`prefix_bounded`, lesson 35-03). The reals below `M` are not finitely many, so a function can be unbounded there.

A weak answer says "`f` converges, so it is bounded". It names no tolerance, no `M` and no `K`, and it is false without "from some input on".
