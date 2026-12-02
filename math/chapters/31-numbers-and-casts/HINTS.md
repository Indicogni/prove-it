<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 31 · Numbers and the casts between them

Four hints for every exercise, the Stretch, the Mixed item, the review, the AI item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words, with the type of every number in it.
- **Hint 2** names where the difficulty sits (a cast around a subtraction or a division, a denominator that could be zero, a product of variables, an inequality to scale) and the tactic whose territory covers it.
- **Hint 3** gives the first line, or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

Each lesson also has a "check your explanation" section: a good answer and a weak answer to the three EXPLAIN IT prompts in `NOTES.md`, and why the weak one is weak. The gate has a rubric for its paper item. You grade your own notes; nobody else does. Write yours before you read these.

## 31-01 · Four number systems, one notation

### 31-01-ex1 hint 1
Each statement is about one operation on two fixed numbers, and the annotation says which type: `(-9 / 4 : ℤ)` is a division of integers, `(5 - 12 : ℕ)` a subtraction of natural numbers. Before you prove anything, check your predicted right side against the one in the file.

### 31-01-ex1 hint 2
The statements are closed: no variables, only numerals, in ℕ or ℤ. Both types have decision procedures that run, so a tactic that evaluates the claim settles it. Which one did the supplied model use?

### 31-01-ex1 hint 3
Each GAP is the model's one line, `decide`. Before you run it, compare the prediction you wrote with the value `#eval` prints for the left side; for a quotient or a remainder, check it as divisor times quotient plus remainder, with the remainder at least 0 and below the size of the divisor. `exact half_nat` fails: it proves a statement about natural numbers.

### 31-01-ex1 hint 4
The full solution is `math/solutions/chapters/31-numbers-and-casts/exercises/01-ex1-one-numeral-many-values/HalfAndGap.lean`.

### 31-01-ex2 hint 1
Three claims about every natural number, each with its negation. Two are about the midpoint `mid lo hi` of natural numbers `lo ≤ hi`: is it at most `hi`, and is it strictly below `hi`? The third is about halving `n` in ℕ, then doubling in ℤ.

### 31-01-ex2 hint 2
Each claim starts with `∀`, so nothing can evaluate it. Try small numbers on paper first, with the type of every number in mind; edge cases such as `lo = hi`, or an odd `n`, are where claims about `/` and `-` on ℕ break. A false claim needs one input where it fails; a true one needs an argument about every input, which `omega` can give once `mid` is unfolded.

### 31-01-ex2 hint 3
A refutation starts `intro h`; then `h` applied to your numbers (and, for a claim with `lo ≤ hi →`, a proof of that comparison, such as `by decide`) is the claim at that input, and `absurd` with `by decide` finishes. A proof starts `intro lo hi h`, then `unfold mid`, then `omega`.

### 31-01-ex2 hint 4
The full solution is `math/solutions/chapters/31-numbers-and-casts/exercises/01-ex2-prove-or-refute-by-type/PickTheType.lean`.

### 31-01-st hint 1
Run `./prove check math/chapters/31-numbers-and-casts/demos/RealsDoNotCompute.lean` and read the three error messages to the end, in order: the `decide` line, the `rfl` line, the `simp` line.

### 31-01-st hint 2
The `decide` message names the instances it unfolded while looking for a decision procedure, then the term where reduction stopped, then a Hint paragraph that says what that term means.

### 31-01-st hint 3
`stuck_at` is the term on the line after "reduction got stuck at". `instance` is the one of the three unfolded instances whose name starts with `Real`. `simp_says` is the whole text after `error:` on the `simp` line. For `why`, read the three messages side by side: does any of them mention an inverse, or a value that is a little off?

### 31-01-st hint 4
The answers are in `math/solutions/chapters/31-numbers-and-casts/exercises/01-st-three-moves-on-real-numbers/ANSWERS.toml`, and a model explanation in `EXPLAIN.md` beside it.

### 31-01 check your explanation
**A good answer, for 31-01-ex2 (prove or refute, by type).**

- *What I proved, and why the statement says what I meant:* "I proved that when `lo ≤ hi` the midpoint `lo + (hi - lo) / 2` of natural numbers is at most `hi`: the gap is computed with nothing cut off, and half of it added to `lo` cannot pass `hi`. I refuted that it is always strictly below `hi`: at `lo = hi = 3` the midpoint is 3. And I refuted that halving in ℕ and doubling gives the number back: at 7 the division drops a half, and 3 · 2 is 6."
- *Which hypothesis or definition, if changed, breaks it:* "The guard `lo ≤ hi` carries the first proof: without it, `mid 8 3` is 8, above `hi`, and the claim is false. Changing the type does not rescue the unguarded claim: with `midZ (lo hi : ℤ) := lo + (hi - lo) / 2`, the probe at `lo = 8`, `hi = 3` is 5, still above `hi`, so the claim stays false. The type changes where the probe lands, not whether it escapes; the guard is what makes it true."
- *What this proof does not establish:* "Each refutation is one counterexample, not a description of every bad input. Nothing here is about `Float`, about a language that rounds integer division toward zero, or about fixed-width integers, where `hi - lo` wraps around when `lo > hi`."

**A weak answer:** "I used omega on one of them and absurd on the other two."

**Why it is weak:** it names moves, not claims. It never says which statements are true, which type or guard makes each one true or false, or which input breaks each false one.

## 31-02 · Casts are functions

### 31-02-ex1 hint 1
The first two theorems state one fact twice, once among natural numbers and once among their casts into `ℤ` or `ℝ`: `pythag_int` goes from `ℕ` to the casts; `pythag_nat` comes back. `sub_of_cast_add` holds a sum computed in `ℕ` under one cast, and its goal solves for `a` among the reals. `cast_sub_of_le` is different: its goal says that a cast passes through a subtraction, and `h : b ≤ a` is the condition for that.

### 31-02-ex1 hint 2
In the first two, the hypothesis and the goal say the same thing in different types, so `exact h` is a type mismatch, and the model's tactic, which brings both to one form before comparing them, does not care which side the fact starts on. In `sub_of_cast_add` the two say different things: `h` gives the sum, the goal one term of it, so bringing both to one form is not enough; first move the cast in `h` down to the variables, then use `h` to rewrite the goal. In `cast_sub_of_le` nothing needs carrying across: the cast in the goal needs moving through `-`, which takes a fact.

### 31-02-ex1 hint 3
The model's line works unchanged in `g1` and `g2`. `g3` starts `push_cast at h`, then `rw [← h]`, and `simp` finishes. `g4` starts `push_cast [h]`.

### 31-02-ex1 hint 4
The full solution is `math/solutions/chapters/31-numbers-and-casts/exercises/02-ex1-carry-a-fact-across/PythagCast.lean`.

### 31-02-ex2 hint 1
`range_len_real`: the range length, computed in `ℕ` and cast into `ℝ`, plus `lo` gives `hi`, when `lo ≤ hi`. `range_len_needs_le`: that equation is not true for every `lo` and `hi`. `mid_le_hi_real`: `(lo + hi) / 2`, rounded down in `ℕ`, is at most `hi`, compared in `ℝ`.

### 31-02-ex2 hint 2
The difficulty is a subtraction or a division in `ℕ` under a cast into `ℝ`. Prove the fact among natural numbers first, where `omega` reads `-` and `/` by a numeral, then carry it into `ℝ` with the cast tactic that takes a fact. For the refutation, go the other way: from the claim at one bad pair back to `ℕ`.

### 31-02-ex2 hint 3
For `range_len_real` and `mid_le_hi_real`, state the fact in `ℕ` as a helper lemma (or a `have hn : … := by omega` inside the GAP), prove it with `omega`, and finish with `exact_mod_cast` applied to it. `range_len_needs_le` starts `intro h`, then `have h1 := h 8 3`; state what `h1` says in `ℕ` and prove it with `exact_mod_cast h1`.

### 31-02-ex2 hint 4
The full solution is `math/solutions/chapters/31-numbers-and-casts/exercises/02-ex2-the-length-of-a-range/RangeLength.lean`.

### 31-02-st hint 1
Each demo has two theorems; only the first has an error. Print each report and look at the left side of its goal: one part still has a single arrow in front of a bracket.

### 31-02-st hint 2
A cast passes through a subtraction only under a condition on the two numbers. Compare the hypotheses of the first and the second theorem in each demo.

### 31-02-st hint 3
For `true_without_fact`, evaluate `hi - lo + lo` at `lo = 8`, `hi = 3` in `ℕ`. For `why`, notice that `zify` did change the goal: it is about `ℤ` now.

### 31-02-st hint 4
The answers are in `math/solutions/chapters/31-numbers-and-casts/exercises/02-st-the-cast-that-stayed/ANSWERS.toml`, with a model explanation in `EXPLAIN.md` beside it.

### 31-02 check your explanation
**A good answer, for 31-02-ex2 (the length of a range).**

- *What I proved, and why the statement says what I meant:* "When `lo ≤ hi`, the range length `hi - lo`, computed in `ℕ` and cast into `ℝ`, plus `lo` is `hi`: the length a dashboard plots is the real difference of the indices. I also proved that the midpoint `(lo + hi) / 2`, rounded down in `ℕ`, is at most `hi` when compared in `ℝ`. Each proof states the fact in `ℕ`, proves it there with `omega`, and carries it into `ℝ` with `exact_mod_cast`."
- *Which hypothesis or definition, if changed, breaks it:* "`lo ≤ hi` does the work: it is what lets the cast pass through the subtraction (`Nat.cast_sub` asks for it). Drop it and the equation is false, as `range_len_needs_le` shows at `lo = 8`, `hi = 3`, where `3 - 8` is 0 in `ℕ`. Write the length as `(hi : ℝ) - lo`, with the cast first, and the equation holds for every pair, but it is then a different quantity from the one the code computes."
- *What this proof does not establish:* "Anything about machine integers, where `hi - lo` can wrap around: `ℕ` and `ℝ` are unbounded. It trusts Mathlib's cast lemmas as the kernel checked them."

**A weak answer:** "I proved the length is correct using casts."

**Why it is weak:** it never says which statement was proved or in which type, never names `lo ≤ hi` as the hypothesis that makes the cast pass through the subtraction, and says nothing about what happens without it.

## 31-03 · The algebra toolbox, part 1

### 31-03-ex1 hint 1
Four statements about real numbers: an identity with a square on the left, an inequality between the mean of `a` and `b` and the larger number `b`, a claim that an expression is positive, and an equation between decimal numerals. Each is closed by one tactic.

### 31-03-ex1 hint 2
Ask of each goal: is it an equation that holds whatever the letters are (multiply out and compare)? A linear inequality that follows from a hypothesis? A claim `0 < e` whose answer is in the shape of `e`? Arithmetic with numbers only? The map in lesson 31-03 puts each kind in one tool's territory.

### 31-03-ex1 hint 3
`square_of_diff` is the model's tool, `ring`. `mean_le_upper` uses `h`, which `ring` cannot read: use the tool that adds hypotheses with weights. `sum_sq_add_one_pos`: `linarith` fails because each square is an unknown to it; use the tool that reads shapes. `tenths`: the tool for numerals.

### 31-03-ex1 hint 4
The full solution is `math/solutions/chapters/31-numbers-and-casts/exercises/03-ex1-pick-the-tool/Toolbox.lean`.

### 31-03-ex2 hint 1
Four claims about a range from `lo` to `hi`. The first two say that the midpoint lies between `lo` and `hi`, once with real numbers and once with natural numbers, where `/` rounds down. The third is an equation about real numbers; the fourth says a real number is positive when `lo < hi`.

### 31-03-ex2 hint 2
The two midpoint claims look the same and need different tools: over ℝ, `/ 2` is exact, and each half is a linear inequality that follows from `h`; over ℕ, `/ 2` rounds, and only one tool knows that rule. The third has no hypothesis, so a tool that reads none is enough. The fourth is a claim `0 < e`.

### 31-03-ex2 hint 3
`mid_between` starts with `constructor`; then one bullet per half, each closed by `linarith`. `mid_between_nat` is one line: `omega` proves the whole "and" at once. `mid_dist` is `ring`. `half_gap_pos` is `positivity` (or `linarith`, since it is linear).

### 31-03-ex2 hint 4
The full solution is `math/solutions/chapters/31-numbers-and-casts/exercises/03-ex2-the-midpoint-stays-inside/MidpointBounds.lean`.

### 31-03-st hint 1
Run `./prove check math/chapters/31-numbers-and-casts/demos/MidpointWrongTool.lean` and read both messages to the end. The first is about `lo_le_mid_nat`, the second about `lo_le_mid_real`.

### 31-03-st hint 2
Under its first line, a `linarith` message lists every fact it worked with, then the goal `False`. Compare the facts with the statement of `lo_le_mid_nat`: one of them is not there, and lesson 31-03 says where it comes from.

### 31-03-st hint 3
`negated_goal` is the line that starts with `a✝`. `omega_reason` is the start of the line after "omega could not prove the goal:", up to the first full stop. For `why_linarith`, ask: is the claim true on ℕ, did `linarith` read `h`, and what does `/` mean on ℕ? For `why_omega`, look at the type of `lo` and `hi` in the second theorem.

### 31-03-st hint 4
The answers are in `math/solutions/chapters/31-numbers-and-casts/exercises/03-st-what-linarith-assumed/ANSWERS.toml`, and a model explanation in `EXPLAIN.md` beside it.

### 31-03 check your explanation
**A good answer, for 31-03-ex2 (the midpoint stays inside).**

- *What I proved, and why the statement says what I meant:* "For any range with `lo ≤ hi`, the midpoint `(lo + hi) / 2` is at least `lo` and at most `hi`, once for real numbers and once for natural numbers, where `/` rounds down; so a probe at the midpoint never leaves the range. I also proved that the distance from `lo` to the real midpoint is half the gap, and that this half is positive when `lo < hi`."
- *Which hypothesis or definition, if changed, breaks it:* "Without `lo ≤ hi`, the midpoint can lie below `lo` (at `lo = 8`, `hi = 2` it is 5). With the code's formula `lo + (hi - lo) / 2` in place of `(lo + hi) / 2` on ℕ, the truncated subtraction changes the claim when `hi < lo`. `half_gap_pos` needs the strict `lo < hi`: at `lo = hi` the half gap is 0."
- *What this proof does not establish:* "It is about ℝ and ℕ, with no bound on size. A program with fixed-width integers can overflow when it adds `lo + hi`, which these theorems do not model. The tools are searches; the kernel checked the terms they built, and the axioms include `Classical.choice`, from Mathlib's construction of ℝ."

**A weak answer:** "linarith for the reals, omega for the naturals, ring and positivity for the other two."

**Why it is weak:** it names tools, not claims. It never says what the midpoint claim means for a binary search, which hypothesis the bounds depend on, or what the theorems leave out, such as overflow.

## 31-04 · Junk values in fields

### 31-04-ex1 hint 1
`div_mul_guarded`: dividing `a` by `b` and multiplying back by `b` gives `a`, provided `b` is not zero. `sum_of_reciprocals`: `1 / a + 1 / b` written over the common denominator `a * b`. `mul_le_mul_self`: if `a` is not negative and at most `b`, then `a * b` is at most `b * b`. `nonneg_int_succ`: one more than a nonnegative integer is a natural number, seen as an integer.

### 31-04-ex1 hint 2
The first two are equations with division, the territory of `field_simp`: it clears every denominator whose guard is in the context (`hb`, or `ha` and `hb`). The third is an inequality between products of variables, out of `linarith`'s territory and inside `nlinarith`'s. The fourth needs `n` replaced by a natural number, which is what `lift` does with the guard `hn`. Each GAP copies the first line of the worked proof above it.

### 31-04-ex1 hint 3
`div_mul_guarded`: `field_simp`. `sum_of_reciprocals`: `field_simp`, then read the goal it leaves; it has no division in it, so `ring` closes it. `mul_le_mul_self`: `nlinarith`. `nonneg_int_succ`: `lift n to ℕ using hn`, then give `n + 1` as the witness with `exact ⟨n + 1, _⟩`, where `_` is a proof that the cast of `n + 1` is `↑n + 1`.

### 31-04-ex1 hint 4
The full solution is `math/solutions/chapters/31-numbers-and-casts/exercises/04-ex1-guard-the-division/GuardedDivision.lean`. Compare each GAP with the worked theorem above it in the same file.

### 31-04-ex2 hint 1
`average total count` is `total / count` in `ℚ`. `average_mul`: with at least one request, the average times the number of requests is the total time. `average_zero`: with no requests, the average is `0`. `average_mul_needs_guard`: the statement of `average_mul` for every `count`, `0` included, is false. `half_even`: when `n` is even, halving it in `ℕ` (which rounds down) and then casting gives the exact half in `ℚ`.

### 31-04-ex2 hint 2
`average_mul` is an equation with a division: `unfold average`, then the tactic that clears denominators; the guard `h` is in the context. `average_zero` is a computation: the denominator is the cast of `0`, and `x / 0 = 0`. For `average_mul_needs_guard`, assume the statement with `intro h`, apply it at a `count` of zero, and let `simp` compute both sides. Pick the `total` with care: at `total := 0` the law holds through the junk value, and you get no contradiction. `half_even` moves a cast through a division in `ℕ`, which is `qify`'s territory once it knows the division is exact.

### 31-04-ex2 hint 3
`average_mul`: `unfold average`, then `field_simp`. `average_zero`: `simp [average]`. `average_mul_needs_guard`: `intro h`, then `have h1 := h 1 0`, then `simp [average] at h1`. `half_even`: `qify [h]`.

### 31-04-ex2 hint 4
The full solution is `math/solutions/chapters/31-numbers-and-casts/exercises/04-ex2-the-average-of-nothing/Average.lean`. The lab's `average_const` in `examples/GuardedAverage.lean` starts the way `average_mul` does.

### 31-04-st hint 1
The first report is about `x / x = 1` for every real `x`, with no guard. The second is about `2 * a * b ≤ a ^ 2 + b ^ 2`, proved by a tactic that was given nothing to work with but the goal.

### 31-04-st hint 2
In each report, the lines after the error message are the state the tactic gave up in: the context, then the line that starts with `⊢`. For the first, compare that goal with the statement. For the second, find the hypothesis whose name ends in `✝`: the tactic put it there.

### 31-04-st hint 3
`goal_left`: `field_simp` did not change the goal. `lhs_at_zero`: `x / x` at `x = 0` is `0 / 0`; lesson 31-04's junk-value pins give its value. `negated_goal`: the tactic assumes the goal is false, so the hypothesis is the goal turned around, with `<`. `hint`: expand each square and look for the term `- 2 * a * b`.

### 31-04-st hint 4
The answers are in `math/solutions/chapters/31-numbers-and-casts/exercises/04-st-the-guard-that-was-missing/ANSWERS.toml`. Lesson 31-04 reads the second report bullet by bullet in its read-the-error block.

### 31-04 check your explanation
**A good answer, for 31-04-ex2 (the average of nothing):**

- *What I proved, and why the statement says what I meant:* "When a service handled at least one request, its average latency times the number of requests is the total time, over exact rational arithmetic. The guard `count ≠ 0` is part of the statement, so the theorem says nothing about a service that handled no requests, and on every other count it means what the formula means on paper."
- *Which hypothesis or definition, if changed, breaks it:* "Without `count ≠ 0` the law is false: at `total := 1`, `count := 0` the average is the junk value `0`, and `0 * 0` is not `1`; `average_mul_needs_guard` proves that. If `average` divided in `ℕ`, the law would also fail where the division rounds down, as `averageOf` did in lesson 12-03."
- *What this proof does not establish:* "That a real service never reports an average with no requests. `average_zero` shows it would report `0`, a perfect score; any caller must check the count first. It also says nothing about how the times were measured, or about `Float`, which a program would use."

**A weak answer:** "I proved the average times the count equals the total, using `field_simp`."

**Why it is weak:** it names the tactic but not the guard, so it does not say which inputs the theorem covers, and it misses that the average of no requests is `0`, which is the point of the exercise.

## 31-05 · Inequalities and targeted algebra

### 31-05-ex1 hint 1
`mul_both`: multiplying both sides of `a ≤ b` by `c`, which is not negative, keeps the order. `square_both`: squaring both sides of `x ≤ y`, when `x` is not negative, keeps it too. `y_eq_two`: from `x + y = 5` and `x - y = 1`, the value of `y`. `sq_sub_sq_of_sub_eq_one`: when `a` is one more than `b`, `a ^ 2 - b ^ 2` equals `a + b`. All numbers are real.

### 31-05-ex1 hint 2
The first two are "the same thing to both sides", the move of `add_both`: `gcongr` pairs the two sides and needs a side condition, which this time is among the hypotheses (`hc`, `hx`). The last two are equations that follow from equations: `linear_combination`, as in `x_eq_three`. For `y_eq_two`, which combination of the two equations removes `x`? For the last one, `a ^ 2 - b ^ 2` factors as `(a + b) * (a - b)`. Statements may use `^`, but your own proof lines cannot write it yet (the checker refuses it): write a square as `x * x`, or pass `sq_nonneg (…)` as a term.

### 31-05-ex1 hint 3
`mul_both` and `square_both`: `gcongr`. `y_eq_two`: subtract `h2` from `h1`, then halve: `linear_combination (h1 - h2) / 2`. `sq_sub_sq_of_sub_eq_one`: multiply `h` by `a + b`. If `linear_combination` fails, read the residue it prints: the goal minus your combination.

### 31-05-ex1 hint 4
The full solution is `math/solutions/chapters/31-numbers-and-casts/exercises/05-ex1-same-thing-to-both-sides/BothSides.lean`. Compare each GAP with the worked theorem whose move it adapts.

### 31-05-ex2 hint 1
`mean_sq`: the product `a * b` is at most the square of the mean `(a + b) / 2`. `three_squares`: the three products of pairs add up to at most the three squares. `budget_scale`: `n` requests of `t` ms, plus 1 ms, against `n` budgets of `b` ms, plus 1 ms. `n` is a natural number, a count, cast into `ℝ`; the times are real, and `t` is within the budget.

### 31-05-ex2 hint 2
The first two are inequalities between products of variables, outside `linarith`'s territory as stated. Each holds because some square is not negative: `((a + b) / 2) ^ 2 - a * b` is a quarter of one square, and twice the difference in `three_squares` is a sum of three squares. Hand those squares to `nlinarith` (or `linarith`) in brackets. `budget_scale` is "the same thing to both sides", twice: `+ 1` on both, and `n *` on both. Statements may use `^`, but your own proof lines cannot write it yet (the checker refuses it): write a square as `x * x`, or pass `sq_nonneg (…)` as a term.

### 31-05-ex2 hint 3
`mean_sq`: `nlinarith [sq_nonneg (a - b)]`. `three_squares`: the squares of `a - b`, `b - c` and `c - a`, all three in the brackets. `budget_scale`: `gcongr`; its side condition is `0 ≤ ↑n`, and the cast of a natural number is never negative.

### 31-05-ex2 hint 4
The full solution is `math/solutions/chapters/31-numbers-and-casts/exercises/05-ex2-mean-and-squares/MeanSquares.lean`. The lab's `examples/AmGmCalc.lean` proves the other form, `2 * a * b ≤ a * a + b * b`.

### 31-05-ex3 hint 1
`cauchy_two`: the square of `a * c + b * d` is at most the product of `a ^ 2 + b ^ 2` and `c ^ 2 + d ^ 2`. `hm_le_am`: for positive `x` and `y`, two divided by the sum of the reciprocals is at most the mean.

### 31-05-ex3 hint 2
`cauchy_two`: expand both sides on paper. The difference is a single square of a difference of two products (Lagrange's identity); hand it to `nlinarith`. `hm_le_am`: a comparison of two fractions with positive denominators is a comparison of cross products. Search for a lemma about `a / b ≤ c / d ↔ …` with `0 < b` and `0 < d`; rewrite with it, clear the denominators `x` and `y` with `field_simp`, and finish with a square. Statements may use `^`, but your own proof lines cannot write it yet (the checker refuses it): write a square as `x * x`, or pass `sq_nonneg (…)` as a term.

### 31-05-ex3 hint 3
`cauchy_two`: `nlinarith [sq_nonneg (a * d - b * c)]`. `hm_le_am`: `rw [div_le_div_iff₀ (by positivity) (by norm_num)]`, then `field_simp`, then `nlinarith` with the square of `x - y`.

### 31-05-ex3 hint 4
The full solution is `math/solutions/chapters/31-numbers-and-casts/exercises/05-ex3-two-classic-inequalities/ClassicInequalities.lean`.

### 31-05-st hint 1
The statement `c * a ≤ b * c` is true: it is `a * c ≤ b * c` with the first product written the other way round. The report shows what `gcongr` made of it.

### 31-05-st hint 2
Each goal in the report starts with `case` and a name, then the context, then the line with `⊢`; the case name is the word after `case`. For each goal, pick numbers that satisfy `h : a ≤ b` and `hc : 0 ≤ c` and see whether the goal can fail; negative numbers and zero are good tries.

### 31-05-st hint 3
`gcongr` paired the parts of `c * a` and `b * c` by position: `c` with `b`, `a` with `c`. A pairing of the wrong parts does not improve with more hypotheses, and `omega` does not work over ℝ. Which change puts `c` in the same place on both sides?

### 31-05-st hint 4
The answers are in `math/solutions/chapters/31-numbers-and-casts/exercises/05-st-four-goals-from-gcongr/ANSWERS.toml`, and `EXPLAIN.md` beside it gives a counterexample for each goal. `examples/GcongrShapes.lean` shows the fix.

### 31-05 check your explanation
**A good answer, for 31-05-ex2 (the mean and the squares):**

- *What I proved, and why the statement says what I meant:* "For all real `a` and `b`, the product is at most the square of the mean, which is the two-square inequality in mean form, and AM–GM when `a` and `b` are not negative; and for three real numbers, the sum of the pairwise products is at most the sum of the squares. Neither has a hypothesis, so they hold for negative numbers too. `budget_scale` says that if each of `n` requests takes at most the budget, then `n` of them plus a fixed overhead take at most `n` budgets plus the same overhead."
- *Which hypothesis or definition, if changed, breaks it:* "`budget_scale` rests on `n` being a count: its cast is never negative, so `gcongr` closes the side condition `0 ≤ ↑n` with `positivity`. Make `n` a real number and the statement is false at `n = -1` with `t < b`, where the inequality turns round. The two squares inequalities need no hypothesis, but they need `ℝ` (or another ordered field): in `ℕ` the square of `a - b` would use subtraction that stops at 0."
- *What this proof does not establish:* "Anything about `Float`, which rounds, or about a real service, where requests overlap."

**A weak answer:** "I proved the inequalities with `nlinarith`."

**Why it is weak:** it names the tactic, not the fact that makes it work (a square is not negative), and says nothing about why `n` must be a count: as a real number, `n = -1` makes `budget_scale` false.

## 31-mx · Mixed

### 31-mx hint 1
`sumTo n` is `0 + 1 + ... + n`. `two_mul_sumTo`: twice that sum is `n * (n + 1)`, in the natural numbers. `sumTo_rat`: the sum itself, cast to the rational numbers, is `n * (n + 1) / 2`.

### 31-mx hint 2
`sumTo` is defined by recursion on `n`, so prove both statements by induction on `n`. In each step, unfold `sumTo (k + 1)` into `sumTo k + (k + 1)`, use the induction hypothesis, and finish with the tactic for polynomial identities. In the rational version, the goal holds the cast of a sum: move the cast inside before you use the induction hypothesis, which is about `↑(sumTo k)`.

### 31-mx hint 3
`two_mul_sumTo`: `induction n with`, zero case `rfl`, step `rw [sumTo, Nat.mul_add, ih]` then `ring`. `sumTo_rat`: zero case `simp [sumTo]`; step `rw [sumTo]`, `push_cast`, `rw [ih]`, `ring`.

### 31-mx hint 4
The full solution is `math/solutions/chapters/31-numbers-and-casts/exercises/mx-triangle-numbers/TriangleNumbers.lean`.

## 31-review · Review

### 31-review hint 1
The teammate proves that one more millisecond on every request raises the average latency by one millisecond, for a nonzero count, and moves one step into a helper. The question is not whether the main proof's rewriting is right, but whether every statement it rests on is true: read the helper's statement as a claim about every natural number it allows.

### 31-review hint 2
Run `./prove axioms` on the file and read which theorems list `sorryAx`. Then ask which natural numbers satisfy the helper's hypothesis, and try the helper at the smallest of them: what is `0 / 0` in `ℚ` (lesson 31-04, `demos/JunkValues.lean`; `average 10 0` in `demos/AverageOfNothing.lean`)? Does the main proof's guard `h` reach the step that needs it?

### 31-review hint 3
The helper is false at `count = 0`, so no proof can fill its `sorry`. Give it the hypothesis `count ≠ 0` instead of `0 ≤ count`; its proof starts `have hq : (count : ℚ) ≠ 0 := by exact_mod_cast hc`.

### 31-review hint 4
The fix is `math/solutions/chapters/31-numbers-and-casts/review/AverageReview.lean`, and a model review comment is in `REVIEW-ANSWER.md` beside it.

## 31-ai1 · AI item

### 31-ai1 hint 1
`lastIndex n` subtracts 1 in the integers, after the cast; the assistant's `lastIndexAI n` subtracts 1 in the natural numbers, before the cast. The assistant says the two are the same function. A claim about every `n` is refuted by one `n`.

### 31-ai1 hint 2
Compute both definitions at `n = 0` on paper: what is `0 - 1` in `ℕ`, and what is it in `ℤ`? Then read the statement of `lastIndexAI_succ`: a length written `m + 1` is never 0, so the theorem is silent exactly where the two differ.

### 31-ai1 hint 3
`ai_agrees_pos`: unfold both definitions, turn `0 < n` into `1 ≤ n` with a `have`, and give that fact to `push_cast` so it can move the cast through `n - 1` (`omega` also works after the unfold). `kill_at_zero`: both sides are closed computations in `ℤ`, so `decide` settles it. `not_equivalent`: assume the `∀`, apply it at 0, and contradict `kill_at_zero`.

### 31-ai1 hint 4
The full solution is `math/solutions/chapters/31-numbers-and-casts/ai/1-cast-placement/LastIndex.lean`, and the verdict with its evidence is `ANSWER.md` beside it.

## 31-gate · Gate 31 and its twin

### 31-gate hint 1
Part A: four facts about natural numbers: a scaled triple, read in `ℝ`; the triangle numbers, computed in `ℕ` and read in `ℚ`; the square of a gap `a - b` with `b ≤ a`, read in `ℤ`; and `2mn ≤ m² + n²`, stated in `ℕ`. Part B: the shipped hypothesis says `((paid - fee : ℕ) : ℚ) < 0`: the subtraction happens in `ℕ`, and only its result lives in `ℚ`. `Shortfall paid fee` is to say "the payment falls short of the fee" for every payment and fee.

### 31-gate hint 2
Each Part A proof turns on one cast, or on deciding where to work. For each fact, ask: which operation sits under a cast, and what does that operation need before the cast can pass through it (lesson 31-02's table)? For `two_mul_le_nat`, which square proves it, and in which number system is that square's subtraction honest? Part B: can the cast of a natural number be negative? Then, for your definition: where should the cast sit so that 3 against 5 gives a negative balance, or can you say "falls short" with no subtraction at all?

### 31-gate hint 3
One key step per theorem. `scaled_triple`: `norm_cast` first. `triangle_rat`: `Nat.even_mul_succ_self n`. `gap_sq`: `push_cast [h]`. `two_mul_le_nat`: `zify` first. `shipped_vacuous`: `rintro ⟨paid, fee, h⟩`. Part B with the cast before the subtraction: `unfold Shortfall`, then `norm_num` for the numbers.

### 31-gate hint 4
The full solution is `math/solutions/chapters/31-numbers-and-casts/gate/CastGate.lean`. Opening it marks the gate "passed with help"; the twin is the retake.

### 31-gate-twin hint 1
Part A: four facts about natural numbers, read in `ℚ`: a triple scaled by a rational `q`; the number of pairs among `n` things, `n * (n - 1) / 2`, for every `n`; the square of a gap `a - b` with `b ≤ a`; and "a product is at most the mean of the squares". Part B: the shipped hypothesis says `((stock - sold : ℕ) : ℚ) < 0`: the subtraction happens in `ℕ`. `Oversold stock sold` is to say "more units were sold than were in stock".

### 31-gate-twin hint 2
For each Part A fact, ask which operation sits under a cast and what it needs. `pairs_rat`: what is `n - 1` at `n = 0`, in `ℕ` and in `ℚ`, and do the two sides still agree there? `amgm_rat`: which square, never negative, makes the difference? Part B: can the cast of a natural number be negative, and where should your definition put the cast? `decide` does not evaluate `ℚ` arithmetic; `norm_num` does.

### 31-gate-twin hint 3
One key step per theorem. `scaled_triple_rat`: `qify at h`. `pairs_rat`: `rcases Nat.eq_zero_or_pos n with hn | hn`. `gap_sq_rat`: `push_cast [h]`. `amgm_rat`: `push_cast` first. `stock_vacuous`: `rintro ⟨stock, sold, h⟩`.

### 31-gate-twin hint 4
The full solution is `math/solutions/chapters/31-numbers-and-casts/gate/twin/CastGateTwin.lean`. Opening it marks the twin "passed with help".

### 31-gate paper rubric
**A complete answer contains these six parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. `paid - fee` is computed in `ℕ`, where subtraction stops at 0: for a payment of 3 and a fee of 5 it gives 0, not −2, and only then is the result cast to `ℚ`. [31-01, 31-02]
2. The cast of a natural number is at least 0, so `((paid - fee : ℕ) : ℚ) < 0` is false for every payment and fee. [31-02]
3. A theorem whose hypothesis never holds is true and says nothing: no payment satisfies it, so it never tells you anything about a real payment. Lean accepts the proof because from a false hypothesis every conclusion follows; the proof checks, the statement is empty. [05-05, 31-01]
4. The repair says "the payment is less than the fee": `(paid : ℚ) - fee < 0` (or the same in `ℤ`), with both numbers cast before the subtraction, or `paid < fee` in `ℕ`, with no subtraction. `repaired` states that a shortfall means `paid < fee`. With the cast first, `3 - 5 = −2` in `ℚ`, which is below 0, so `Shortfall 3 5` holds. [31-02]
5. The two-square inequality on paper (for natural numbers, AM–GM): `(m − n)² = m² − 2mn + n²` by expanding the product and collecting the two middle terms (distributivity and commutativity); a square is never negative, so `0 ≤ m² − 2mn + n²`, and adding `2mn` to both sides gives `2mn ≤ m² + n²`. [31-03, 31-05]
6. The subtraction `m − n` must happen in `ℤ` (or `ℚ`, `ℝ`): in `ℕ`, with `m = 1` and `n = 3`, `m − n` stops at 0, so `(m − n)²` is 0, while `m² − 2mn + n²` computed in `ℤ` is 4: the expansion is false. The statement is about `ℕ`, so the proof moves it to `ℤ` (`zify`), proves it there, and nothing is lost because the cast from `ℕ` to `ℤ` preserves `+`, `*` and `≤` in both directions. [31-02]

**A weak answer:** "The balance can't be negative, so the theorem is wrong; use `paid < fee` instead. For the inequality: `(m − n)² ≥ 0`, expand, done."

**Why it is weak:** it calls the theorem wrong when it is true and empty; it never says where the subtraction happens or why the cast is at least 0; and it expands `(m − n)²` without saying that the expansion needs integer subtraction, which is the one step the gate is about.

### 31-gate-twin paper rubric
**A complete answer contains these five parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. `stock - sold` is computed in `ℕ`: for a stock of 7 and 9 sold it gives 0, not −2, and the cast of a natural number to `ℚ` is at least 0, so the hypothesis is false for every stock and sale, and the theorem says nothing about the warehouse. [31-01, 31-02]
2. The repair: "more units were sold than were in stock", `(stock : ℚ) - sold < 0` with the cast first, or `stock < sold` in `ℕ`; `stock_repaired` says that oversold means `stock < sold`. [31-02]
3. `n(n − 1)` is a product of two consecutive numbers, so one of them is even and so is the product; the division by 2 in `ℕ` then has no remainder, and the cast passes through it. [31-02, 31-04]
4. At `n = 0`, `n − 1` is 0 in `ℕ` and −1 in `ℚ`, so the cast does not pass through `n − 1` there. [31-01, 31-02]
5. The statement still holds at 0, because both sides are a product with the factor `n = 0`: the left side is `0 * 0 / 2 = 0` and the right side is `0 * (−1) / 2 = 0`. The step through `n − 1` needs `1 ≤ n`, so the proof treats 0 by computation and every other `n` with the cast lemma. [31-02, 31-04]

**A weak answer:** "Natural-number stock can't go negative. The pairs formula is `n(n − 1)/2`, which is always a whole number, so the cast is fine."

**Why it is weak:** it does not say where the subtraction happens, so it does not explain why the hypothesis is impossible rather than unlikely; and "the cast is fine" misses the one input, `n = 0`, where the cast does not pass through `n − 1`, which is why the proof needs a case split.
