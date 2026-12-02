<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 09 · Recursion, termination and specifications

Four hints for every exercise, the Stretch, the Mixed item, the review, the AI item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the shape of the goal or of the definition you must take apart (an `if` to split, a list or a proof to induct on, a measure that must shrink, an equation to unfold) and the move that does it.
- **Hint 3** gives the first line, or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

Each lesson also has a "check your explanation" section: a good answer and a weak answer to the three EXPLAIN IT prompts in `NOTES.md`, and why the weak one is weak. Each gate has a rubric for its paper item. You grade your own notes; nobody else does. Write yours before you read these.

## 09-01 · A short spec and a fast implementation

### 09-01-ex1 hint 1
The distance from `a` to `b` is the same as the distance from `b` to `a`, for every two natural numbers. The `split`s are done; each of the four cases needs one line.

### 09-01-ex1 hint 2
Put the cursor in each case and read its two hypotheses, one per `if`: a test, or its negation with `¬`. After the splits every goal is a plain equation between subtractions, and the hypotheses say which number is larger. That is linear arithmetic, the territory of `omega`. In one case the two hypotheses cannot both hold; `omega` sees that too.

### 09-01-ex1 hint 3
Each GAP is `omega`.

### 09-01-ex1 hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/01-ex1-distance-both-ways/NatDist.lean`.

### 09-01-ex2 hint 1
Started with any running total `acc`, the loop `overLoop` ends at `acc` plus the spec's total of the amounts above `t`.

### 09-01-ex2 hint 2
The loop calls itself with a new accumulator, so the induction on `xs` must keep `acc` general, as in `countLoop_eq`. In the second case, open `overLoop` and `totalOver` with `rw`. The goal now holds two recursive calls, `overLoop t xs (acc + x)` and `overLoop t xs acc`, one in each branch of the `if`. `rw [ih]` rewrites the first call it matches and leaves the other, so take the `if` apart with `split` first and use `ih` inside each case.

### 09-01-ex2 hint 3
`induction xs generalizing acc`, `next => rfl`, `next x xs ih =>`, then `rw [overLoop, totalOver]` and `split`; in each case, `rw [ih]` and then `omega`.

### 09-01-ex2 hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/01-ex2-total-over-a-threshold/OverLoop.lean`.

### 09-01-ex2m hint 1
For every bound `m` and every `n`, the numbers among `0, 1, …, n` that are at least `m` number `n + 1 - m`, with `-` stopping at `0`.

### 09-01-ex2m hint 2
Induct on `n`; nothing but `n` changes in the recursive call, so no `generalizing`. The model's base case is `rfl` because `evensUpTo 0` is the number `1`. `atLeastUpTo m 0` is an `if` whose test mentions the unknown `m`, so Lean cannot compute it: open it with `rw` and `split` it, as in the step. `omega` knows `-` on natural numbers, including that it stops at `0`.

### 09-01-ex2m hint 3
`induction n`; the base case is `rw [atLeastUpTo]`, `split`, and `omega` in each case; the step is `rw [atLeastUpTo, ih]`, `split`, and `omega` in each case.

### 09-01-ex2m hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/01-ex2m-numbers-past-a-bound/AtLeastUpTo.lean`.

### 09-01-st hint 1
For the answers: after `unfold`, the goal holds two `if`s. Read which one is gone in the two goals after `r2`, and which case under `r6` has hypotheses about `total` that no number satisfies. For the proof: a total of at least `100` ships free.

### 09-01-st hint 2
Compare the state before and after `r2`: the `if` that was replaced is the one `split` took apart, and its test is the new hypothesis. For the impossible case, read the two hypotheses of each case after `r6`. For `free_shipping`, unfold `shipping` and split its `if`: one case is `0 = 0`, and in the other the new hypothesis contradicts `h`.

### 09-01-st hint 3
`free_shipping` starts `unfold shipping`, then `split`; the cases close with `rfl` and `omega`.

### 09-01-st hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/01-st-which-if-splits-first/ShippingSplit.lean`; the protected answers are `ANSWERS.toml` in the same folder, and the model answer for `NOTES.md` is its `EXPLAIN.md`.

### 09-01-ex3 hint 1
Whatever `euclid a b` returns divides `a` and `b`, and every common divisor of `a` and `b` divides it.

### 09-01-ex3 hint 2
`euclid` is defined by well-founded recursion, so `rfl` will not unfold it. `fun_induction euclid a b with` gives one case per branch of its `if` (08-05): in `case1` the second number is `0` and is already replaced by `0`; in `case2` you get a hypothesis `ih` that the answer is a gcd of `b` and `a % b`. Build `IsGcd` with `refine ⟨…, …, ?_⟩`, giving the two divisibility facts as terms and leaving the last clause for `intro`; take `ih` apart with `obtain`. The case `b = 0` uses `Nat.dvd_refl` and `Nat.dvd_zero`.

### 09-01-ex3 hint 3
The key fact moves divisibility between `a % b` and `a`, for a divisor of `b`. Use `.mp` to go from `a % b` to `a`, and `.mpr` back:

```lean
/-- info: Nat.dvd_mod_iff {k m n : Nat} (h : k ∣ n) : k ∣ m % n ↔ k ∣ m -/
#guard_msgs in
#check Nat.dvd_mod_iff
```

In `case2`, the first clause is `(Nat.dvd_mod_iff h1).mp h2`, where `h1` and `h2` are the first two parts of `ih`.

### 09-01-ex3 hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/01-ex3-euclid-meets-the-spec/EuclidSpec.lean`.

### 09-01 check your explanation
**A good answer, for 09-01-ex2 (total over a threshold):**

- *What I proved, and why the statement says what I meant:* "For every threshold `t`, list `xs` and start value `acc`, `overLoop t xs acc = acc + totalOver t xs`. With `acc = 0` that is the claim I care about: the one-pass loop reports the same total as the plain definition. The statement holds for every `acc` because the proof needs it at the new accumulator in each step."
- *Which hypothesis or definition, if changed, breaks it:* "If the loop tested `t ≤ x` while the spec tests `t < x`, the two would differ on every list that contains `t` itself, for example `t = 5`, `xs = [5]`: the loop says `5`, the spec `0`. The proof breaks if `ih` is used before `split`: the goal has two recursive calls with different accumulators, and `rw [ih]` rewrites only one."
- *What this proof does not establish:* "Anything about speed, or that `totalOver` is what the payments team means by 'flagged'; it ties two definitions in this file to each other."

**A good answer, for 09-01-ex2m (numbers past a bound):**

- *What I proved:* "For every bound `m` and every `n`, the numbers among `0, 1, …, n` that are at least `m` number `n + 1 - m`, where `-` stops at `0`, so a bound above `n` gives `0`."
- *What breaks it:* "Writing the closed form as `n - m`: it forgets that `n` itself is counted, so it is off by one whenever `m ≤ n`. The proof breaks if I copy the model's `rfl` for the base case: `atLeastUpTo m 0` is an `if` on the unknown `m`, so it needs a `split` there too."
- *What it does not establish:* "That `n + 1 - m` is faster to compute; nothing here measures time. It trusts the definition of the count."

**A weak answer:** "I used the model's tactics, split and omega, and it passed."

**Why it is weak:** it names tactics, not the claim; it does not say which definition the theorem trusts, why `acc` had to stay general, or what the theorem leaves out.

## 09-02 · Specifying a sort

### 09-02-ex1 hint 1
`sorted_2449`: build a proof that `[2, 4, 4, 9]` is in order, using only the three rules. `not_sorted_254`: you hold a proof `h` that `[2, 5, 4]` is sorted; show that no such proof can exist. `four_mem`: show that `4` is one of the elements of `[2, 4, 9]`.

### 09-02-ex1 hint 2
Building: only `cons` can conclude `Sorted` of a list with two or more elements, and `apply Sorted.cons` leaves two goals, the comparison and the shorter list. Each comparison is arithmetic. Refuting: after the supplied `cases h`, the one case holds two unnamed premises; `next _ hrest =>` names the second, and `cases hrest` asks again. Membership: `rw [List.mem_cons]` turns `a ∈ b :: l` into `a = b ∨ a ∈ l`; `right` or `left` picks a side.

### 09-02-ex1 hint 3
`sorted_2449` continues `· apply Sorted.cons`, `· omega`, `· apply Sorted.cons`, `· omega`, `· exact Sorted.single 9`, with the bullets nested. `not_sorted_254` is `next _ hrest =>`, then `cases hrest` and `next h54 _ => omega`. `four_mem` goes `right`, `rw [List.mem_cons]`, `left`, `rfl`.

### 09-02-ex1 hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/02-ex1-build-a-derivation/SortedBuild.lean`.

### 09-02-ex2 hint 1
`headSort_sorted`: whatever list you give `headSort`, what comes back is sorted. `headSort_not_perm`: on the input `[2, 1]`, what comes back is not a rearrangement of `[2, 1]`.

### 09-02-ex2 hint 2
`headSort` is defined by two rows, one for `[]` and one for `x :: _`, so split `xs` the same way: `cases xs` gives one goal per row. In each goal Lean can compute `headSort` of that shape, and the result is a list that one rule concludes without premises. The second theorem is about lists written out in full, as `badSort_not_perm` is.

### 09-02-ex2 hint 3
`cases xs`, then `next => exact Sorted.nil` and `next x rest => exact Sorted.single x`. The second theorem is `decide`.

### 09-02-ex2 hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/02-ex2-the-sort-that-keeps-one/HeadSort.lean`.

### 09-02-ex2m hint 1
`alwaysOne_complete`: whenever `n` has a divisor strictly between `1` and `n`, `alwaysOne n` is not `none`. `alwaysOne_unsound`: it is false that every answer of `alwaysOne` is a divisor strictly between `1` and `n`.

### 09-02-ex2m hint 2
`a ≠ b` means `a = b → False`, so completeness hands you, after `intro`, an equation `alwaysOne n = none`. `alwaysOne n` computes to `some 1`, and `cases` on an equation between two different constructors leaves nothing, as `cases h` did in `neverFinds_sound`. For soundness, assume it as `h` and apply it, as `neverFinds_incomplete` applies its `h`: pick a number, and give the answer `alwaysOne` returns there with a proof that it returns it. Write that proof as `(by rfl)`, with `by`: the bare term `rfl` is refused here with a message that it is not introduced, although the tactic `rfl` is.

### 09-02-ex2m hint 3
`intro n _ h`, then `cases h`. For the second: `intro h`, then `have h1 := h 4 1 (by rfl)`; `h1` claims `1 < 1`, among other things. `obtain ⟨h11, _, _⟩ := h1` and `omega` finish.

### 09-02-ex2m hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/02-ex2m-the-finder-that-always-answers/AlwaysOne.lean`.

### 09-02-st hint 1
The supplied proof `mem_12` takes a membership hypothesis apart; the questions ask what each step leaves. Then prove that every element of `[2, 9, 4]` is at most `9`.

### 09-02-st hint 2
Read `List.mem_cons` as one step: `a ∈ b :: l` is "`a = b`, or `a ∈ l`". So one use on `x ∈ [1, 2]` gives an "or" whose right side is about the tail, a list one element shorter, and `rcases` makes one goal per side. The list `[]` has no elements, so a hypothesis `x ∈ []` cannot have been built. For `le_nine_of_mem`, peel `h` three times; each time the left side is an equation that `omega` can use.

### 09-02-st hint 3
Read the states with `./prove goals` on the file, or with the cursor at the end of each anchored line. The proof starts `rcases List.mem_cons.mp h with h2 | h`, then `· omega` for the first case and the same `rcases` inside the second; it ends with `cases h` on `x ∈ []`.

### 09-02-st hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/02-st-one-element-at-a-time/MemPeel.lean`, with `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 09-02 check your explanation
**A good answer, for 09-02-ex2m (the finder that always answers):**

- *What I proved, and why the statement says what I meant:* "`alwaysOne` keeps the completeness promise, because it never returns `none`, and breaks the soundness promise, because at `n = 4` its answer `1` is not a divisor strictly between `1` and `4`. The statements are the two promises applied to this finder, so they say exactly which promise it keeps."
- *Which hypothesis or definition, if changed, breaks it:* "If `IsSoundFinder` wrote `1 ≤ d` instead of `1 < d`, my proof at `n = 4` would fail, since `1` divides `4`; `alwaysOne` would still be unsound, but only `n = 0` or `n = 1` would show it. If `alwaysOne` returned `none` at `4`, the completeness proof would fail."
- *What this proof does not establish:* "That any finder meets both promises, or that a real search for divisors is correct. Each promise alone is met by a finder that does no work; only both together say what a finder must do."

**A good answer, for 09-02-ex2 (the sort that keeps one):**

- *What I proved:* "Every output of `headSort` is sorted, for every input, and on `[2, 1]` the output is not a permutation of the input. So `headSort` meets the `Sorted` half of `IsSortOf` and misses the permutation half."
- *What breaks it:* "Changing `headSort` to return two elements in input order would break `headSort_sorted` on `[2, 1]`; changing `Sorted.single` to need a premise would break the `x :: _` case."
- *What it does not establish:* "That `headSort` sorts anything. The second theorem is checked on one input, not all; and the first one shows that `Sorted` alone cannot tell a sort from a function that drops elements."

**A weak answer:** "I proved headSort is sorted, so the specification holds."

**Why it is weak:** it treats one half of the specification as the whole. `badSort` and `headSort` meet `Sorted` and are not sorts; the answer does not mention the permutation half or what the theorem leaves out.

## 09-03 · Termination

### 09-03-ex1 hint 1
Each lemma says that a measure shrinks at one recursive call. `width_shrinks`: the width `hi - lo` gets smaller when `lo` moves up to the midpoint. `sub_shrinks`: `a` gets smaller when you take `b` away.

### 09-03-ex1 hint 2
Each statement is linear arithmetic over the natural numbers: sums, differences, comparisons, and a division by the literal 2. That is `omega`'s territory (07-05). The hypotheses are what make each statement true; `omega` reads them from the context.

### 09-03-ex1 hint 3
Each gap is one line: `omega`.

### 09-03-ex1 hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/03-ex1-measures-that-shrink/Shrinking.lean`.

### 09-03-ex2 hint 1
`skip_shrinks`: the steps left, `n - i`, shrink when the counter jumps to `i + k + 1`, while `i < n`. `countStep_past`: when `n ≤ i`, `countStep k i n` is 0.

### 09-03-ex2 hint 2
`skip_shrinks` is the same kind of fact as `steps_left_shrink` in the model, with a bigger jump. `countStep_past` is a fact about a definition that `rfl` cannot unfold, so follow `sumFrom_self`: replace the call by the body with `rw [countStep]`, then take the `if` apart with `split`. Read what each case knows: in the case where the `if` was true, Lean adds `i < n`, and your `h : n ≤ i` says the opposite.

### 09-03-ex2 hint 3
`skip_shrinks` is `omega`. `countStep_past` is `rw [countStep]`, then `split`, then `omega` in the first case and `rfl` in the second.

### 09-03-ex2 hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/03-ex2-a-loop-that-skips/StepLoop.lean`. Compare it with `sumFrom_self` in `examples/CountingLoop.lean`.

### 09-03-ex2m hint 1
`gcdSub_zero_right`: with 0 on the right, the gcd by subtraction returns the left number. `gcdSub_self`: the gcd of a number with itself is that number.

### 09-03-ex2m hint 2
`rfl` and `decide` cannot unfold `gcdSub`, so open one call with `rw [gcdSub]`, as `euclid_zero` does, and take each `if` apart with `split`. Put the cursor after every `split` and read both cases: the hypothesis of each case says which branch you are in. A case with an impossible hypothesis closes by `contradiction` or `omega`. When `split` has already seen a condition in an earlier case, it does not ask about it again. In `gcdSub_self`, the last branch calls `gcdSub (a - a) a`: rewrite `a - a` to `0` with a `have` proved by `omega`, then open the equation a second time.

### 09-03-ex2m hint 3
`gcdSub_zero_right` starts `rw [gcdSub]`, `split`; the first case is `omega`, the second needs one more `split`. `gcdSub_self` starts the same way; in its last case write `have h0 : a - a = 0 := by omega` and `rw [h0, gcdSub]`, then `split` once more.

### 09-03-ex2m hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/03-ex2m-subtraction-gcd/GcdSubFacts.lean`. Compare it with `euclid_zero` in `examples/EuclidSteps.lean`.

### 09-03-st hint 1
The goal Lean prints for a recursive call says: the measure at the call is smaller than the measure before it. Above the line are the facts Lean knows at that call. For your proof: when `a` is not 0, `b % a` is smaller than `a`.

### 09-03-st hint 2
A hypothesis that is not an argument comes from the `if` around the call: the call sits in one branch, and the condition of that branch holds there. For `gcdMod`, the measure is `a`, and at the call the new first argument is `b % a`. The proof uses the library fact about remainders from the lesson's `#check` card, which needs `0 < a`.

### 09-03-st hint 3
For `euclidMeasureOnly`, the supplied hypothesis is the negation of the `if`'s test, and it names the branch the call sits in. For `gcdMod`, the goal has the shape "measure at the call `<` measure before", with the new first argument on the left. The proof is `exact Nat.mod_lt b (by omega)`: `omega` turns `h : ¬a = 0` into the `0 < a` that `Nat.mod_lt` asks for.

### 09-03-st hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/03-st-the-goal-decreasing-by-sees/SwappedEuclid.lean`; the protected answers are `ANSWERS.toml` in the same folder, and the model answer for `NOTES.md` is its `EXPLAIN.md`.

### 09-03 check your explanation
**A good answer, for 09-03-ex2 (a loop that skips):**

- *What I proved, and why the statement says what I meant:* "`skip_shrinks`: when `i < n`, the steps left `n - i` are smaller after the counter jumps to `i + k + 1`. It is the goal Lean prints for the recursive call of `countStep`, so it is what makes Lean accept the definition: every run of the loop ends. `countStep_past`: when `n ≤ i`, `countStep k i n = 0`, proved through the equation of `countStep`, because `rfl` cannot unfold a definition by well-founded recursion."
- *Which hypothesis or definition, if changed, breaks it:* "Without `i < n` the lemma is false: at `i = n` both differences are 0. If the loop kept going while `i ≤ n`, the measure `n - i` would not shrink at the call with `i = n`, and Lean would refuse the definition. Without `h : n ≤ i` in `countStep_past`, the loop counts at least the number `i`."
- *What this proof does not establish:* "How many steps the loop takes or how long it runs; that `countStep` counts the right numbers in general (only the `#guard` inputs are tested); anything about the compiled program's memory."

**A good answer, for 09-03-ex2m (the gcd by subtraction):**

- *What I proved:* "`gcdSub a 0 = a` and `gcdSub a a = a` for every `a`, through the equation `gcdSub.eq_1`: one `rw` per call, one `split` per `if`. `decide` could not have done it even for one number, because `gcdSub` is irreducible inside proofs by default."
- *What breaks it:* "If the second branch of `gcdSub` returned `b` instead of `a`, `gcdSub_zero_right` would be false: `gcdSub 5 0` would be 0. If the measure did not shrink at a call, Lean would refuse the definition, and there would be no equation to rewrite with."
- *What it does not establish:* "That `gcdSub` returns a greatest common divisor; how many subtractions it makes. Termination is not the question here: Lean's acceptance of the definition is the proof of that."

**A weak answer:** "Lean accepted the function, so it terminates and is correct, and I used split and omega."

**Why it is weak:** acceptance says every call ends, not that the answer is right; it names tactics instead of the statement, and it leaves out what the proof does not cover.

## 09-04 · `partial`, fuel and `partial_fixpoint`

### 09-04-ex1 hint 1
`g1`: in the case `n ≤ 1` the count answered `Outcome.done 0`, and you must show the walk from `n` takes `k` steps. `g2` and `g3`: two facts about the count from 12, one with enough budget and one without. `g4`: the walk from 12 takes 9 steps, by the rules.

### 09-04-ex1 hint 2
In `g1`, `h` is an equation between two outcomes built with the same constructor, `Outcome.done`. `cases h` asks how such an equation can hold, and the answer sets `k` to `0`; then the rule `Reaches.stop` needs `n ≤ 1`, which `split at h` put in the context. `collatzFuel` is structural, so Lean can run it on fixed inputs inside a proof (`g2`, `g3`). `Reaches` is a set of rules with nothing to run, so `g4` goes through the sound theorem.

### 09-04-ex1 hint 3
`g1`: `cases h`, then `exact Reaches.stop n (by assumption)`. `g2` and `g3`: `decide`. `g4`: `exact collatzFuel_sound 10 12 9 twelve_in_ten`.

### 09-04-ex1 hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/04-ex1-what-the-budget-says/BudgetFacts.lean`.

### 09-04-ex2 hint 1
When the search reports `Search.found m`, the number `m` is at most `bound`. The search checks `bound < n` before it looks at `n`, so a number past the bound is never reported.

### 09-04-ex2 hint 2
Copy the model's shape: induction on the fuel, generalizing `n`; `rw [searchUpTo] at h` opens one call; two `split at h` lines take the two `if`s apart; `cases h` on each equation between search results. Only the case where `h` becomes `Search.found n = Search.found m` changes. After `cases h`, `m` is `n`, and the first `split at h` left the hypothesis `¬bound < n` in the context.

### 09-04-ex2 hint 3
In the found case, after `cases h`, the goal `n ≤ bound` follows from `¬bound < n` by `omega`. Everything else is the model, line for line.

### 09-04-ex2 hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/04-ex2-the-search-stays-in-bounds/SearchBound.lean`. Compare it with `searchUpTo_sound` in `examples/BoundedSearch.lean`.

### 09-04-ex2m hint 1
When the budgeted halving count answers `Outcome.done k`, halving `n` again and again takes it below 2 in `k` steps, by the rules of `HalvesTo`.

### 09-04-ex2m hint 2
The function has the same shape as `collatzFuel`, so the proof has the model's shape: induction on the fuel, generalizing `n` and `k`; `rw [halveFuel] at h`; `split at h` twice; `cases h` on each equation between outcomes. The side conditions differ. `split at h` hands you `n ≤ 1` or `¬n ≤ 1`, and the rules ask for `n < 2` or `2 ≤ n`. `by assumption` looks for a hypothesis of exactly the type asked for, so it fails there; read the error.

### 09-04-ex2m hint 3
Replace the two side-condition arguments `(by assumption)` with `(by omega)`: `exact HalvesTo.stop n (by omega)` and `exact HalvesTo.step n _ (by omega) (ih _ _ (by assumption))`.

### 09-04-ex2m hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/04-ex2m-halving-down-to-one/HalveSound.lean`. Compare it with `collatzFuel_sound` in `examples/FuelSound.lean`.

### 09-04-st hint 1
For the answers: `split at h` takes the first `if` or `match` in `h` apart, one goal per branch, and each goal records which branch it is in. For the proof: an answer `Outcome.done 0` can only come from the branch `n ≤ 1`.

### 09-04-st hint 2
After `split at` an `if`, the cases are named after the two ways the test can come out, and the new hypothesis `h✝` is the test or its negation. After `split at` a `match`, the cases are named `h_1`, `h_2`, one per row, and `heq✝` records what the matched call returned. `cases h` on an equation between different constructors leaves nothing. For `collatzFuel_done_zero`, `cases fuel` splits the fuel into `0` and a successor, with one `next` for each; in the recursive case, `h` says `Outcome.done (k + 1) = Outcome.done 0`, and `k + 1` is never `0`.

### 09-04-st hint 3
`cases fuel`, then `next => cases h`. In the second `next fuel =>`: `rw [collatzFuel] at h`, `split at h`; the first case is `assumption`; the second is `split at h` with `cases h` in each of its two cases.

### 09-04-st hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/04-st-what-split-at-leaves/SplitAtStates.lean`; the protected answers are `ANSWERS.toml` in the same folder, and the model answer for `NOTES.md` is its `EXPLAIN.md`.

### 09-04 check your explanation
**A good answer, for 09-04-ex2 (the search stays in bounds):**

- *What I proved, and why the statement says what I meant:* "`searchUpTo_le_bound`: whenever the bounded search answers `Search.found m`, `m ≤ bound`. The hypothesis is the answer itself, so the theorem speaks about every run that finds something, for every property `p`, start and budget. It is a soundness statement: it says the answer is in range, not that an answer exists."
- *Which hypothesis or definition, if changed, breaks it:* "If `searchUpTo` tested `p n` before `bound < n`, it could report a number past the bound, and the theorem would be false. Without the hypothesis `h` the conclusion is about an arbitrary `m` and is false. The proof uses the test `¬bound < n` from the first `split at h`; that test is the reason the theorem holds."
- *What this proof does not establish:* "That the search finds a number when one exists up to the bound; that `Search.exhausted` means none exists (true for this code, but not proved here); that any budget is enough. `Search.outOfFuel` proves nothing."

**A good answer, for 09-04-ex2m (halving down to one):**

- *What I proved:* "`halveFuel_sound`: whenever the budgeted halving count answers `Outcome.done k`, the rules of `HalvesTo` derive that halving `n` takes it below 2 in `k` steps. The rules are written separately from the code, so the theorem ties the answer to a description, not to the code itself."
- *What breaks it:* "If `halveFuel` returned `Outcome.done 0` without the test `n ≤ 1`, the `stop` rule could not be applied. If the rules said `n ≤ 2` where the code tests `n ≤ 1`, the theorem would be false for `n = 2`. The proof relies on the side conditions matching up to `omega`."
- *What it does not establish:* "How large `k` is for a given `n`, or which budget is enough; `outOfFuel` answers say nothing; and that `HalvesTo` is the description I wanted is my reading, not a theorem."

**A weak answer:** "Fuel makes the function terminate, so the answers are correct, and the proof is the same as the lesson's."

**Why it is weak:** fuel makes every call end, but it does not make an answer right; that is what the soundness theorem shows. The answer names no statement, and it leaves out that `outOfFuel` and the existence of an answer are not covered.

## 09-05 · Verifying `insert`

### 09-05-ex1 hint 1
Inserting `x` into a sorted list gives a sorted list. The case of the rule `cons` is done; you finish the cases of the rules `nil` (the list was `[]`) and `single` (the list was `[y]`).

### 09-05-ex1 hint 2
Each case ends by building a proof of `Sorted` of a short list with a rule. `insert x []` computes to `[x]`, a list with one element. In the case `single`, `split` has made two goals, tagged `isTrue` and `isFalse`: `Sorted [x, y]` with the hypothesis `x ≤ y`, and `Sorted (y :: insert x [])` with `¬x ≤ y`. A list of two elements is sorted by the rule `cons`, which asks for the first at most the second and for the tail sorted. The hypothesis has an inaccessible name; `(by assumption)` finds it, and `(by omega)` derives `y ≤ x` from `¬x ≤ y`.

### 09-05-ex1 hint 3
The case `nil` is `exact Sorted.single x`. The case `isTrue` is `exact Sorted.cons x y [] (by assumption) (Sorted.single y)`. The case `isFalse` may start with `rw [insert]`, then builds `Sorted [y, x]` the same way, with `(by omega)` for the premise. The `rw` is optional: `exact` sees through `insert x []` by itself, because `insert` is defined by structural recursion and computes on a list it knows, unlike `euclid` in lesson 09-03.

### 09-05-ex1 hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/05-ex1-the-first-two-rules/InsertEasy.lean`.

### 09-05-ex2 hint 1
Inserting the elements of `xs`, one at a time, into a sorted `ys` gives a sorted list, whatever `ys` is, as long as it is sorted.

### 09-05-ex2 hint 2
Induction on `xs`, as in `insertionSort_sorted`. But `insertAll (x :: xs) ys` calls `insertAll xs (insert x ys)`: the accumulator changes. An induction hypothesis about the fixed `ys` cannot be used at `insert x ys`, so keep `ys` general, as in lesson 08-04. The hypothesis `h` mentions `ys`, so it is generalized with it, and `ih` then takes a list and a proof that it is sorted.

### 09-05-ex2 hint 3
The first line is `induction xs generalizing ys`. The first case is `next => exact h`. The second is `next x xs ih =>`, then apply `ih` to `insert x ys` and to `insert_sorted x ys h`. `insertAll_nil_sorted` is `insertAll_sorted` at `ys = []`, with `Sorted.nil`.

### 09-05-ex2 hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/05-ex2-insert-them-all/InsertAll.lean`.

### 09-05-ex2m hint 1
Taking the same `c` from every element of a sorted list keeps it sorted. Taking every element from `10` does not: some sorted list comes out in the wrong order.

### 09-05-ex2m hint 2
`shift_sorted` has the shape of `double_sorted`: rule induction on `h`, one case per rule, each rebuilt by the same rule with the new values; in the case `cons`, `x - c ≤ y - c` follows from `hxy : x ≤ y` by `omega`, which knows that `-` stops at `0`. `flip_unsorted` is a negation, `(∀ xs, …) → False`: `intro h`, then apply `h` to one sorted list whose image is not sorted, with a derivation of `Sorted` for it built by the rules. What comes back is a proof that the image is sorted; take it apart with `cases`, as `not_sorted_142` did in lesson 09-02.

### 09-05-ex2m hint 3
`shift_sorted`: copy `double_sorted` and change the values to `x - c`, `y - c` and `shift c rest`. `flip_unsorted`: `intro h`, then `have h2 := h [1, 2] (Sorted.cons 1 2 [] (by decide) (Sorted.single 2))`; `flip 10 [1, 2]` is `[9, 8]`. `cases h2` leaves one case, whose comparison says `9 ≤ 8`; `next h98 _ => omega`.

### 09-05-ex2m hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/05-ex2m-which-map-keeps-order/MapOrder.lean`.

### 09-05-st hint 1
The questions ask what the hypothesis `ih` and the goal hold at the line where the demo fails. The proof asks for the hard step of `insert_sorted`: `y` stays in front, and `x` goes into `z :: rest`.

### 09-05-st hint 2
At the failing line, `split` has taken apart the `if` of the goal, not the one in `ih`. Read the goal's case: it carries the test as a hypothesis with a dagger. In the proof, unfold `insert` in `h` and in the goal, then `split` the goal and `split at h` in each case. Pair the cases: where the tests agree, `h` is the last premise of `Sorted.cons`; where they disagree, two hypotheses contradict each other.

### 09-05-st hint 3
Read the state with `./prove goals chapters/09-recursion-and-specs/demos/InsertIfLeft.lean`, at the step marked `f2`. The proof starts `rw [insert] at h`, `rw [insert]`, `split`; each case then starts `split at h`, with `Sorted.cons y x (z :: rest) (by omega) h` or `Sorted.cons y z (insert x rest) hyz h` where the tests agree, and `omega` where they disagree.

### 09-05-st hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/05-st-the-if-left-in-ih/ConsInsert.lean`, with `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 09-05 check your explanation
**A good answer, for 09-05-ex2 (insert them all):**

- *What I proved, and why the statement says what I meant:* "Inserting the elements of any list into a sorted list, one at a time, gives a sorted list; so `insertAll xs []` always returns a sorted list. The statement quantifies over every `xs` and every sorted `ys`, which is what the accumulator can be at any step of the loop."
- *Which hypothesis or definition, if changed, breaks it:* "The hypothesis `h`: `insertAll [] [2, 1]` is `[2, 1]`. If `insert` put `x` after the first element that is at least `x` instead of before it, `insert_sorted` would fail, and with it this theorem. Without `generalizing ys` the proof breaks, though the statement stays true."
- *What this proof does not establish:* "That `insertAll` keeps the elements of its input: `Sorted` is only half of the sort's specification, and a function returning `[]` meets it too. Nothing about running time, or about element types other than `Nat`."

**A good answer, for 09-05-ex2m (which map keeps order):**

- *What I proved:* "For every `c`, taking `c` from every element sends a sorted list of natural numbers to a sorted list, by rule induction on the proof that the input is sorted. And taking every element from `10` does not: `[1, 2]` is sorted and goes to `[9, 8]`, which is not."
- *What breaks it:* "In `shift_sorted`, the hypothesis `h`: `shift 0 [2, 1]` is `[2, 1]`. The case `cons` uses only that the map keeps `≤`; `flip` reverses `≤`, which is exactly where its proof would break, and why one counterexample settles `flip_unsorted`."
- *What it does not establish:* "Nothing about lists of integers, where `-` does not stop at `0`; nothing about `flip c` for other `c`, although the same counterexample works for every `c` at least `2`."

**A weak answer:** "I did induction on h and used omega for the arithmetic, and Lean accepted it."

**Why it is weak:** it names tactics, not claims. It does not say what was proved for which inputs, which hypothesis the result depends on, or that sortedness is only half of what a sort must promise.

## 09-06 · Run it: a verified function in a real program, in your own project

### 09-06-ex1 hint 1
Each statement compares one value read from a literal array with a literal answer. Work out the left side in your head first: which index, which reader (`?` or `!`), how many elements after `push`.

### 09-06-ex1 hint 2
No variable appears in any statement, so Lean can compute both sides to values and compare them. That is the territory of `rfl` and `decide` (chapter 03). The worked `get_some` shows the move.

### 09-06-ex1 hint 3
Each GAP is one line: `rfl`. `decide` works as well.

### 09-06-ex1 hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/06-ex1-reading-an-array/ArrayReads.lean`.

### 09-06-ex2 hint 1
`addReading x lines` is sorted, for every reading and input. `addChecked_ok` starts from a hypothesis: the stricter program returned `Except.ok out`. Neither statement asks anything about which lines count as numbers.

### 09-06-ex2 hint 2
For `addReading`, unfold the program's name and read the goal: the outermost function is `insert`, and `insert_sorted` needs a proof that the list it inserts into is sorted; one theorem in the file says exactly that about `sortNumbers lines`. For `addChecked_ok`, follow `checkRange_ok` in `examples/CheckedRange.lean`: the definitions are in `h`, not in the goal, so unfold them `at h`, and split the `if` `at h`. In the case where the check fails, `h` says that an error became `Except.ok out`. In the other case, `cases h` replaces `out` by what the program returns.

### 09-06-ex2 hint 3
`unfold addReading`, then `exact insert_sorted x (sortNumbers lines) (sortNumbers_sorted lines)`. For the second: `unfold addChecked checkReading at h`, then `split at h`. In the first case, `cases h`, then `constructor`, then `assumption` for the limit and `exact addReading_sorted x lines` for the sort. In the second case, `cases h` alone.

### 09-06-ex2 hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/06-ex2-the-sorted-output/SortedOutput.lean`.

### 09-06-ex2m hint 1
`gcdOfPair_isGcd_swap`: the gcd of `p.1` and `p.2` divides `p.2`, divides `p.1`, and every common divisor of `p.2` and `p.1` divides it. `gcd3_isGcd3`: `gcd3 a b c` divides each of `a`, `b` and `c`, and every common divisor of the three divides it.

### 09-06-ex2m hint 2
Both specs are conjunctions, so the proof is an anonymous constructor `⟨…, …, …⟩` with one entry per part, as in the model. For the swap, read the `#check` cards of `Nat.gcd_dvd_left`, `Nat.gcd_dvd_right` and `Nat.dvd_gcd` (lesson 09-01) and ask which one now proves the first part, and in which order `Nat.dvd_gcd` wants its two divisibility facts. For three numbers, a divisibility fact about `gcd3 a b c` and `a` passes through `Nat.gcd a b`: chain two facts with `Nat.dvd_trans`. The last part uses `Nat.dvd_gcd` twice, one call inside the other.

### 09-06-ex2m hint 3
The swap is `⟨Nat.gcd_dvd_right p.1 p.2, Nat.gcd_dvd_left p.1 p.2, fun _ hb ha => Nat.dvd_gcd ha hb⟩`. For three numbers, the first part is `Nat.dvd_trans (Nat.gcd_dvd_left (Nat.gcd a b) c) (Nat.gcd_dvd_left a b)`, and the last part is `fun _ ha hb hc => Nat.dvd_gcd (Nat.dvd_gcd ha hb) hc`.

### 09-06-ex2m hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/06-ex2m-the-gcd-tool/GcdTriples.lean`.

### 09-06-st hint 1
An axiom list names every axiom a declaration depends on, through every theorem and definition it uses. `sorryAx` is the axiom a `sorry` stands for. The questions ask where that `sorry` shows up, and where it does not.

### 09-06-st hint 2
Follow the uses: which theorem calls `insertionSort_sorted` in its proof? Then look at the body of `main`: does it call any theorem, or only definitions? For the GAP itself, the statement is about every list, so induct on the list, as in lesson 09-05.

### 09-06-st hint 3
For the proof: `induction xs`, then `next => exact Sorted.nil` and `next x xs ih => exact insert_sorted x (insertionSort xs) ih`. For question 3, copy the list exactly as `./prove axioms` prints it for `main`.

### 09-06-st hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/exercises/06-st-two-axiom-lists/ShellAxioms.lean`, the answers are in `ANSWERS.toml` beside it, and the model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 09-06 check your explanation
**A good answer, for 09-06-ex2 (the sorted output):**

- *What I proved, and why the statement says what I meant:* "Whatever lines come in, `addReading` returns a sorted list, and whenever `addChecked` returns `Except.ok out`, the reading was within the limit and `out` is sorted. The statements quantify over every limit, reading and array of lines; the second speaks only about successes, which is what the check promises, and the witness shows a success can happen."
- *Which hypothesis or definition, if changed, breaks it:* "Changing `insert` or `insertionSort` can break it, because both proofs end in their theorems; so can changing the test in `checkReading`, which gives the limit half. Changing the parsing cannot: the proofs never look at it, since sortedness holds for every list."
- *What this proof does not establish:* "That the right lines are read as numbers, that no number is lost or added (the permutation half, 10-05), that the error message is the right one, or anything about reading input, printing, the compiler or the runtime."

**A good answer, for 09-06-ex2m (the gcd tool):**

- *What I proved:* "For every pair, the printed number meets the gcd spec in either order, and the three-number version meets the spec for three."
- *What breaks it:* "Defining `gcd3` as `Nat.gcd a c` breaks the part about `b`; the swap breaks if the two divisibility facts are not exchanged."
- *What it does not establish:* "How a line becomes a pair or a triple, which lines are skipped, or what is printed. It rests on core's three gcd facts and the standard axioms."

**A weak answer:** "The program is verified, because the sort is proved."

**Why it is weak:** it names no statement, and the claim is too large: the theorems cover the pure functions for every input, not the parsing, the input and output, or the compiled program.

## 09-mx · Mixed

### 09-mx hint 1
Three claims about one step of the Collatz walk. `collatzNext_double`: whatever `n` is, one step from `2 * n` gives back `n`. `collatzNext_odd_even`: if `n` leaves remainder 1 when divided by 2, one step from `n` gives an even number. `odd_to_sixteen`: there is an odd number whose next step is 16. Before you write a line, ask of each claim: is it about every number, or about one number I get to choose?

### 09-mx hint 2
- `collatzNext_double` and `collatzNext_odd_even` are about a number you do not know, so `decide` cannot run them, and `omega` sees `collatzNext (2 * n)` as one opaque atom. Open the definition with `unfold collatzNext` (07-01), then take its `if` apart with `split` (09-03): one goal per branch, each with the test as a hypothesis. What is left in each branch is arithmetic with remainders, which `omega` settles. The first claim is a `∀`, so it starts with `intro` (06-01).
- `odd_to_sixteen` is an `∃`: you choose the number (06-04). Solve `3 * n + 1 = 16` and check that your answer is odd. With the number given, both parts are claims about closed numbers.

### 09-mx hint 3
First lines: `collatzNext_double` starts `intro n`, then `unfold collatzNext`, then `split`. `collatzNext_odd_even` starts `unfold collatzNext`, then `split`. `odd_to_sixteen` starts `refine ⟨5, ?_, ?_⟩` (or `exists 5`), and each remaining goal is a `decide`.

### 09-mx hint 4
The reference solution is `solutions/chapters/09-recursion-and-specs/exercises/mx-one-collatz-step/CollatzStep.lean`, and why each claim needs the moves it does is in `EXPLAIN.md` next to it. Compare your choices from hint 1 with it before you read the proofs.

## 09-review · Review

### 09-review hint 1
The theorem says that the gcd of 21 and 14, computed by `gcdSub`, is 7. The pull request says the proof is one line because Lean "only has to compute the left side", and that CI is flaky. Those are claims. Find out what the check says before you read the proof.

### 09-review hint 2
`./prove check 09-review` reports a type mismatch at `rfl`: `rfl` proves that something equals itself, and Lean could not turn `gcdSub 21 14` into `7` to see that. Look at how `gcdSub` is defined: its calls are on `b - a` and `a - b`, and it carries `termination_by` and `decreasing_by`. Lesson 09-03 says what Lean does, and does not do, with a definition by well-founded recursion inside a proof. The `#guard` line runs compiled code; it is a test, not a proof.

### 09-review hint 3
Go through the equation of `gcdSub` one call at a time, as `demos/WfIrreducible.lean` does for `gcdSub 12 18`. Replace `rfl` by `by`, then on the next lines `rw [gcdSub]` and `show gcdSub 7 14 = 7`: the `show` names the call the `if` reduces to. Repeat until the call is `gcdSub 0 7`. Without the `show` lines, `rw [gcdSub]` also rewrites inside the branches the `if` never takes, and the goal grows instead of shrinking.

### 09-review hint 4
The fixed proof is `solutions/chapters/09-recursion-and-specs/review/RetryPeriod.lean`, and a model review comment is `solutions/chapters/09-recursion-and-specs/review/REVIEW-ANSWER.md`. Write your own comment before you open the second one.

## 09-ai1 · AI item

### 09-ai1 hint 1
The assistant's theorem is proved and true. The question is which function it is about: it assumes `hdef`, the equation of `firstDivisorFrom`. Can anyone supply `hdef`?

### 09-ai1 hint 2
A `partial` definition is an opaque constant inside proofs (`demos/PartialOpaque.lean`): no `rfl`, no `unfold`, no equation. So `hdef` cannot be proved, and the theorem cannot be applied to the search that runs. The fix is a definition that does come with an equation and a proof rule: the copy `firstDivisorOpt`, marked `partial_fixpoint`, whose rule is `firstDivisorOpt.partial_correctness`.

### 09-ai1 hint 3
In the `helpers` region: `theorem firstDivisorOpt_eq (n d : Nat) : firstDivisorOpt n d = if n % d = 0 then some d else firstDivisorOpt n (d + 1) := by rw [firstDivisorOpt]`. For `g1`, start with `apply firstDivisorOpt.partial_correctness n (fun _ r => n % r = 0) _ d r h`, then `intro f ih k r hk` and `split at hk`, as in `findFrom_sound`.

### 09-ai1 hint 4
The full solution is `solutions/chapters/09-recursion-and-specs/ai/1-partial-def/FirstDivisor.lean`, and the verdict with its evidence is `ANSWER.md` in the same folder.

## 09-gate · Gate 09 and its twin

### 09-gate hint 1
Four proofs. `half_lt`: halving a number that is at least 2 gives a smaller number; `log2` uses this to stop. `maxList_mem`: the number `maxList x xs` returns is one of `x`, or an element of `xs`. `le_maxList`: every element of `x :: xs` is at most that number. `log2_double`: for a positive `n`, `log2 (2 * n)` is one more than `log2 n`. Start with `half_lt`: until it is proved, `log2` and every theorem about it depend on its `sorry`.

### 09-gate hint 2
- `half_lt`: no recursion here; it is linear arithmetic about `n / 2`, and the hypothesis says `n` is at least 2.
- `maxList_mem` and `le_maxList`: induction on the list `xs` (08-01). In the step, `maxList x (y :: ys)` opens to an `if` on `x ≤ y`, and each branch calls `maxList` with a different first argument, `y` or `x`. The induction hypothesis must therefore hold for every first argument, so keep `x` general (08-04): `induction xs generalizing x`. Open `maxList` with `rw [maxList]` and take the `if` apart with `split` (09-03). For membership, `rw [List.mem_cons]` turns a goal `a ∈ b :: l` into `a = b ∨ a ∈ l`, and `rcases List.mem_cons.mp h with h | h` splits a hypothesis the same way (09-02).
- `le_maxList`: in the step an element `z` of `x :: y :: ys` is `x`, or `y`, or in `ys`. Name the three cases first, then use the hypothesis at the right first argument: in the branch that calls `maxList y ys`, `ih y` covers `y` and every element of `ys`, and `x ≤ y` covers `x`.
- `log2_double`: `log2` is defined by well-founded recursion, so `rfl` and `decide` do not unfold it by default (09-03). Open one call with `rw [log2]`; it opens `log2 (2 * n)` and leaves `log2 n` alone. Then `split` on the test `2 * n < 2`.

### 09-gate hint 3
First lines: `half_lt` is `omega`. `maxList_mem` and `le_maxList` start `induction xs generalizing x`, with `next =>` for the empty list and `next y ys ih =>` for the step, and the step starts `rw [maxList]`. In `le_maxList`, start each case with `intro z hz`. `log2_double` starts `rw [log2]`, then `split`; in the second branch, `have h2 : 2 * n / 2 = n := by omega`, then `rw [h2]`.

### 09-gate hint 4
The reference solution is `solutions/chapters/09-recursion-and-specs/gate/MaxAndLog.lean`. Before you open it, run `./prove check --gate 09` and read which theorem and which check the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

### 09-gate paper rubric
**A complete answer contains these six parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. The base case: for the empty list, the only element of `[x]` is `x`, and `maxList x []` is `x` by the first equation of `maxList`, so `x ≤ x`. [09-02]
2. The induction hypothesis is stated in full and says "for every `x`": for every number `a` and every `z` in `a :: ys`, `z ≤ maxList a ys`. A hypothesis about the one `x` you started with is the weak one. [08-04]
3. The step names the three places an element `z` of `x :: y :: ys` can sit: `z` is `x`, `z` is `y`, or `z` is in `ys`. [09-02]
4. The case `x ≤ y`: `maxList x (y :: ys)` is `maxList y ys`, and the hypothesis is used with first argument `y`. It gives `y ≤ maxList y ys` and covers every `z` in `ys`; for `z = x`, `x ≤ y ≤ maxList y ys`. [09-03]
5. The case `y < x`: `maxList x (y :: ys)` is `maxList x ys`, and the hypothesis is used with first argument `x`. It gives `x ≤ maxList x ys` and covers every `z` in `ys`; for `z = y`, `y < x ≤ maxList x ys`. [09-03]
6. Section 2: with `x` fixed, the hypothesis speaks only about `maxList x ys`, while the case `x ≤ y` meets `maxList y ys`; `generalizing x` makes it a statement about every first argument, which includes `y`. Section 3: returning `x` meets membership and fails the upper bound (on `[1, 7]`); returning a number at least as large as every element, such as the sum of the list, meets the upper bound and fails membership. If `m` is in the list and every element is at most `m`, then `m` is an element that no element exceeds: the largest element, and no other number has both properties. [09-02]

**A weak answer:** "Induction on the list. Base case is trivial. In the step, split on the if and use the induction hypothesis, then omega. You need generalizing x or Lean complains. Both halves are needed because the spec has two parts."

**Why it is weak:** "trivial" hides which equation is used; "use the induction hypothesis" does not say with which first argument, which is the whole point of the step; the three positions of `z` are missing, and so is the chain `x ≤ y ≤ maxList y ys`; "Lean complains" names no reason; and "the spec has two parts" says nothing about which wrong function each half rules out.

### 09-gate-twin hint 1
Four proofs. `tenth_lt`: dividing a number that is at least 10 by 10 gives a smaller number; `digits` uses this to stop. `minList_mem`: the number `minList x xs` returns is one of `x`, or an element of `xs`. `minList_le`: that number is at most every element of `x :: xs`. `digits_mul_ten`: for a positive `n`, `10 * n` has one more digit than `n`. Start with `tenth_lt`: until it is proved, `digits` and every theorem about it depend on its `sorry`.

### 09-gate-twin hint 2
- `tenth_lt`: linear arithmetic about `n / 10`; the hypothesis says `n` is at least 10.
- `minList_mem` and `minList_le`: induction on `xs`, keeping `x` general (08-04), because the step's two branches call `minList` with first argument `x` or `y`. Open `minList` with `rw [minList]` and take the `if` apart with `split` (09-03). Membership goals and hypotheses go through `List.mem_cons` (09-02).
- `minList_le`: in the step, `z` is `x`, or `y`, or in `ys`. Name the three cases first, then use the hypothesis at the first argument of the call in that branch.
- `digits_mul_ten`: `digits` is defined by well-founded recursion, so `rfl` and `decide` do not unfold it by default (09-03). Open one call with `rw [digits]`, then `split` on the test `10 * n < 10`.

### 09-gate-twin hint 3
First lines: `tenth_lt` is `omega`. `minList_mem` and `minList_le` start `induction xs generalizing x`, with `next =>` and `next y ys ih =>`, and the step starts `rw [minList]`. `digits_mul_ten` starts `rw [digits]`, then `split`; in the second branch, `have h2 : 10 * n / 10 = n := by omega`, then `rw [h2]`.

### 09-gate-twin hint 4
The reference solution is `solutions/chapters/09-recursion-and-specs/gate/twin/MinAndDigits.lean`. Before you open it, run `./prove check --gate 09 --twin` and read which theorem and which check the report names.

### 09-gate-twin paper rubric
**A complete answer contains these six parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. The base case: the only element of `[x]` is `x`, and `minList x []` is `x` by the first equation of `minList`, so `x ≤ x`. [09-02]
2. The induction hypothesis is stated in full and says "for every `x`": for every number `a` and every `z` in `a :: ys`, `minList a ys ≤ z`. [08-04]
3. The step names the three places an element `z` of `x :: y :: ys` can sit: `z` is `x`, `z` is `y`, or `z` is in `ys`. [09-02]
4. The case `x ≤ y`: `minList x (y :: ys)` is `minList x ys`, and the hypothesis is used with first argument `x`. It gives `minList x ys ≤ x` and covers every `z` in `ys`; for `z = y`, `minList x ys ≤ x ≤ y`. [09-03]
5. The case `y < x`: `minList x (y :: ys)` is `minList y ys`, and the hypothesis is used with first argument `y`. It gives `minList y ys ≤ y` and covers every `z` in `ys`; for `z = x`, `minList y ys ≤ y < x`. [09-03]
6. Section 2: with `x` fixed, the hypothesis speaks only about `minList x ys`, while the case `y < x` meets `minList y ys`; `generalizing x` covers every first argument. Section 3: always returning `0` meets the lower bound and fails membership (on `[5, 8]`); returning `x` meets membership and fails the lower bound (on `[7, 1]`). A number that is in the list and at most every element is the smallest element, and no other number has both properties. [09-02]

**A weak answer:** "Same as the maximum, with the inequality flipped. Induction, split, omega. generalizing is needed. Both halves because a spec needs both."

**Why it is weak:** "the same with the inequality flipped" skips which branch calls which first argument, and in the twin the branches are the other way round; the three positions of `z` and the two chains of inequalities are missing; no reason is given for `generalizing`; and no wrong function is named for either half.
