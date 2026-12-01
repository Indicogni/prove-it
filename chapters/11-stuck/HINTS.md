<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 11 · Stuck: triage a failing proof

Four hints for every exercise, the review, the Mixed item, the AI item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the kind of stuck (a bug in the code, a false statement, what the proof carries is too weak, a missing lemma) or the shape of the goal, and the tool that fits it: the questions of figure I58 in 11-01.
- **Hint 3** gives the first line, the counterexample's inputs, or the key lemma's name.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

## 11-01 · Four reasons a proof is stuck

### 11-01-ex1 hint 1
`nextDelay_le` says the next wait is never longer than `maxDelay`, for every pair of numbers. `nextDelay_doubles` says that when twice the delay is at most `maxDelay`, the next wait is exactly twice the delay, and `nextDelay_capped` that otherwise the wait is `maxDelay` itself. Before you change anything, find out whether the teammate's code keeps the first promise.

### 11-01-ex1 hint 2
Ask Q1 of figure I58 first: is there a counterexample to the theorem? In the case where the teammate's guard holds, the stuck goal is `2 * delay ≤ maxDelay`, and `omega`'s constraints describe a delay at most the ceiling whose double is not. If you find such numbers, ask Q2: on them, does the code do what the comment says? If not, it is kind (a), a bug in the code: fix the code and keep the statements.

### 11-01-ex1 hint 3
Delay 3 under a ceiling of 5 breaks the promise: the teammate's guard asks whether 3 is at most 5 and doubles to 6. The guard must test the new wait: `if 2 * delay ≤ maxDelay then 2 * delay else maxDelay`. Then `nextDelay_le` starts `by_cases hc : 2 * delay ≤ maxDelay` (the new guard, so that `ite_eq_left hc` matches), `nextDelay_doubles` is `rw [nextDelay, ite_eq_left h]`, and `nextDelay_capped` is `rw [nextDelay, ite_eq_right (by omega)]`.

### 11-01-ex1 hint 4
The full solution is `solutions/chapters/11-stuck/exercises/01-ex1-fix-the-backoff/BackoffGuard.lean`. Compare it with `examples/RefundFixed.lean`: the same repair, a guard that tests the new value instead of the old one.

### 11-01-ex2 hint 1
`spend_ok`: if the cost is at most the balance, paying it leaves a balance that, with the cost added back, is the balance you started with. `spend_refused`: if the cost is more than the balance, nothing changes. Look for an input that meets `cost ≤ balance` and is refused by the teammate's code.

### 11-01-ex2 hint 2
Q1 of figure I58: look for a counterexample at the edges, where the guard `cost < balance` and the hypothesis `cost ≤ balance` disagree. Then Q2: on that input, should the wallet pay? If the code refuses what it should allow, it is kind (a), a bug in the code: fix the guard, keep the statements.

### 11-01-ex2 hint 3
Balance 5 and cost 5: the hypothesis holds, the teammate's guard refuses, and `spend 5 5 + 5` is 10, not 5. The guard should be `cost ≤ balance`. Then `spend_ok` is `rw [spend, ite_eq_left h]` followed by `omega`.

### 11-01-ex2 hint 4
The full solution is `solutions/chapters/11-stuck/exercises/01-ex2-spend-the-whole-balance/SpendBoundary.lean`.

### 11-01-ex2m hint 1
`le_tri` says the `n`-th triangular number is at least `n`. `tri_zero` and `tri_succ` say how the triangle grows: no rows, no dots; and row `n + 1` adds `n + 1` dots. Check the classmate's definition against `1 + 2 + ⋯ + n` for a small `n` before you prove anything.

### 11-01-ex2m hint 2
Q1 of figure I58: is `le_tri` false for the classmate's `tri`? The stuck step's constraints force `k = 0` and `tri 0 = 0`, a state a real run reaches, so it is no bad state: it is `n = 1`. Q2: does the code compute what the comment says there? If not, it is kind (a), a bug in the code.

### 11-01-ex2m hint 3
The classmate's `tri 1` is `0`, but a triangle with one row has one dot. The step should add `n + 1`: `| n + 1 => tri n + (n + 1)`. The induction step then reads `show k + 1 ≤ tri k + (k + 1)`, then `omega`; `tri_zero` and `tri_succ` are `rfl`.

### 11-01-ex2m hint 4
The full solution is `solutions/chapters/11-stuck/exercises/01-ex2m-the-triangle-off-by-one/TriangleOffByOne.lean`.

### 11-01-st hint 1
For each attempt, the question is not how to finish the proof but why it stopped: is the theorem false (for the code as written, or as stated), or is it true and the proof is short of something?

### 11-01-st hint 2
Ask the questions of figure I58 in order. Q1: try small inputs, `0`, `1`, `2`, and evaluate each function by hand. If one breaks the claim, Q2: does the code do what its comment says on that input? (a) if not, (b) if it does. If no input breaks it, Q3: in the induction, does `ih` admit a state that breaks the stuck goal and that no real run reaches? (c) if so, (d) if not.

### 11-01-st hint 3
Attempt 2 fails at width 1 and depth 1, and attempt 4 at `n = 1`: compare each answer with the comment above its function. Attempt 3 is an induction whose `ih` admits a previous reading of 2. Attempt 1 holds for every pair of lists you try; the step it needs is a fact about the length of a joined list.

### 11-01-st hint 4
The answers, with the reason for each, are in `solutions/chapters/11-stuck/exercises/01-st-name-the-kind/EXPLAIN.md`.

### 11-01 check your explanation
**A good answer, for 11-01-ex2 (spend the whole balance):**

- *What I proved, and why the statement says what I meant:* "With the guard `cost ≤ balance`, a wallet pays any purchase it can afford, including one that costs exactly its balance, and refuses one it cannot afford. Balance 5 and cost 5 broke `spend_ok` for the teammate's code; a wallet should be able to spend everything, so I changed the code, not the promise."
- *Which hypothesis or definition, if changed, breaks it:* "Back to `cost < balance` and `spend_ok` fails at balance 5, cost 5. Without `h`, `spend_ok` is false whenever the cost is larger than the balance."
- *What this proof does not establish:* "Nothing about two purchases at once, about costs in fractions of a credit, or about a wallet stored in a machine integer."

**A good answer, for 11-01-ex2m (the triangle off by one):**

- *What I proved:* "With row `n + 1` adding `n + 1` dots, `tri n` is at least `n` for every `n`, and `tri` satisfies the two equations that define the triangular numbers. For the classmate's version, `n = 1` was a real counterexample: `tri 1` was 0."
- *What breaks it:* "Adding `n` instead of `n + 1` breaks `le_tri` at `n = 1`, and `tri_succ` everywhere."
- *What it does not establish:* "The closed form `n * (n + 1) / 2`, or any bound sharper than `n ≤ tri n`."

**A weak answer:** "The proof failed, so I changed things until it passed."

**Why it is weak:** it names no input that broke the promise, and it does not say why the code changed and not the statement. Changing the statement would also have made the check pass.

## 11-02 · Find the counterexample first

### 11-02-ex1 hint 1
Each claim is about every natural number, so one input where it fails is enough to refute it. `not_sub_add_cancel` says that taking `b` away from `a` and adding it back gives `a`. `not_div_two_mul_two` says that halving `n` and doubling the result gives `n`.

### 11-02-ex1 hint 2
This is kind (b) territory: a false statement, and the job is Q1 of figure I58, finding the counterexample. On `Nat`, subtraction stops at 0 and `/` rounds down. So try an `a` smaller than `b`, and an odd `n`. The proof has the shape of `not_refund_le_cap` in lesson 11-02: `intro h`, then `have hBad := h …` at your input, then `exact absurd hBad (by decide)`.

### 11-02-ex1 hint 3
`a = 0`, `b = 1`: the first GAP is `have hBad := h 0 1` and `exact absurd hBad (by decide)`. `n = 1`: the second GAP is `intro h`, `have hBad := h 1` and the same `exact` line.

### 11-02-ex1 hint 4
The full solution is `solutions/chapters/11-stuck/exercises/02-ex1-one-input-is-enough/OneInput.lean`.

### 11-02-ex2 hint 1
`refundFixed` adds the refund when the new balance stays within `cap`, and otherwise returns `cap`. Claim 1: the result is at most `cap`. Claim 2: the result is at least the old balance. Claim 3: the same as claim 2, but only for a balance that starts within the cap.

### 11-02-ex2 hint 2
Look for a counterexample first. The edge the claims differ on is a balance that starts above the cap: what does `refundFixed` do to it? If an input breaks a claim, refute it like `not_refund_le_cap` (`intro h`, apply `h`, `absurd` and `decide`); remember that a claim with a hypothesis needs `(by decide)` for it. If no input breaks a claim, prove it with the moves of lesson 11-01: `intro`, `by_cases hc : balance + amount ≤ cap`, then `rw [refundFixed, ite_eq_left hc]` or `rw [refundFixed, ite_eq_right hc]` in each case.

### 11-02-ex2 hint 3
Claims 1 and 3 are true; claim 2 is false at balance 150, amount 10, cap 100. In claim 1, case pos, the goal after the rewrite is the guard `hc` itself; case neg is `omega`. In claim 3, case pos is `omega`; case neg needs the hypothesis: `exact h`.

### 11-02-ex2 hint 4
The full solution is `solutions/chapters/11-stuck/exercises/02-ex2-prove-or-refute-the-refund/RefundClaims.lean`.

### 11-02-ex2m hint 1
`a ∣ b` is read "a divides b": some `k` has `b = a * k`. Claim 1: a divisor of `b` divides `b * c`. Claim 2: a divisor of `b + c` divides `b`. Claim 3: 3 divides `n * (n + 1)` for every `n`.

### 11-02-ex2m hint 2
Look for a counterexample first: 0, 1, small primes, equal values. `decide` checks divisibility of fixed numbers, so `example : ¬ 3 ∣ 1 * 2 := by decide` in a scratch file tests a candidate. If an input breaks a claim, refute it like `not_dvd_mul_split` in lesson 11-02. If none does, write the proof: a divisibility you can name a factor for is an anonymous constructor, and `Nat.dvd_trans` chains two of them.

### 11-02-ex2m hint 3
Claim 1 is true: `intro a b c h`, then `exact Nat.dvd_trans h ⟨c, by rfl⟩` (`b ∣ b * c`, with `c` as the factor). Claim 2 is false at `a = 2`, `b = 1`, `c = 1`. Claim 3 is false at `n = 1`.

### 11-02-ex2m hint 4
The full solution is `solutions/chapters/11-stuck/exercises/02-ex2m-prove-or-refute-divisibility/DivisorClaims.lean`.

### 11-02-st hint 1
The file holds four results in order: a box below 10, a box below 5, a box below 6, and one `#eval`. A docstring above `#guard_msgs` is Lean's message for the line under it; a theorem with no such docstring passed.

### 11-02-st hint 2
`∀ n < B` covers the inputs `0`, `1`, … up to `B - 1`, and never `B` itself. Compare two boxes that differ by one: the input the larger box adds is the only new case.

### 11-02-st hint 3
The box below 5 passes and the box below 6 fails, so the first failing input is the one the second box adds. For question 4, ask which inputs the passing check evaluated.

### 11-02-st hint 4
The answers are in `solutions/chapters/11-stuck/exercises/02-st-the-box-was-too-small/ANSWERS.toml`. Write yours before you open it.

### 11-02 check your explanation
**A good answer, for 11-02-ex2 (the refund claims):**

- *What I proved, and why the statement says what I meant:* "`refundFixed` never leaves a wallet above its cap (claim 1), and never lowers a balance that starts within the cap (claim 3). Claim 2, that it never lowers any balance, is false: a wallet at 150 with a cap of 100 ends at 100."
- *Which hypothesis or definition, if changed, breaks it:* "Dropping `balance ≤ cap` from claim 3 makes it claim 2, which is false. Changing the guard back to `amount ≤ cap` breaks claim 1, at balance 80, amount 50, cap 100."
- *What this proof does not establish:* "Whether lowering an over-cap balance is what the business wants: the refutation shows the code does it, not that it should. Nothing about the deployed service."

**A good answer, for 11-02-ex2m (the divisor claims):**

- *What I proved:* "A divisor of `b` divides every multiple `b * c`. A divisor of a sum need not divide one term (2 divides 1 + 1, not 1), and 3 need not divide `n * (n + 1)` (at `n = 1` the product is 2)."
- *What breaks it:* "Claim 2 becomes true if `a ∣ c` is added; claim 3 becomes true with a third consecutive factor."
- *What it does not establish:* "The refutations say nothing about how often the claims fail, only that they are false as stated."

**A weak answer:** "I tried to prove all three claims, and the ones that did not work I refuted."

**Why it is weak:** a failed proof is not evidence that a claim is false (M72). It names no counterexample, so it cannot say whether the code or the statement is at fault, and it says nothing about what each hypothesis does.

## 11-03 · Find the lemma: hover, `#check`, the naming convention, `exact?`, Loogle

### 11-03-ex1 hint 1
Each theorem is a fact the library already proves, word for word: the length of two joined lists is the sum of their lengths; reversing a list keeps its length; a number that divides `b` and `c` divides `b + c`. You do not prove any of them from scratch. You find each one's name and use it.

### 11-03-ex1 hint 2
This is the second rung of the ladder (figure I28 in 11-03): guess the name, then `#check` it. Read the left side or the conclusion from the outside in and turn each symbol into its word: `.length` is `length`, `++` is `append`, `.reverse` is `reverse`, `∣` is `dvd`, `+` is `add`. Put the namespace in front: `List.` for the lists, `Nat.` for the numbers.

### 11-03-ex1 hint 3
The names are `List.length_append`, `List.length_reverse` and `Nat.dvd_add`. The first two take their lists as implicit arguments, so `exact List.length_append` is the whole line; the third needs the two hypotheses, `exact Nat.dvd_add hb hc`.

### 11-03-ex1 hint 4
The full solution is `solutions/chapters/11-stuck/exercises/03-ex1-guess-the-name/GuessTheName.lean`.

### 11-03-ex2 hint 1
`prevSlot_lt`: one step back in a ring buffer with at least one slot always lands on a real slot, a number below `capacity`. `bucket_le`: the remainder of `key` divided by `capacity` is never larger than `key`.

### 11-03-ex2 hint 2
For `prevSlot_lt`, the third rung, `exact?`, fails while the goal says `prevSlot`: the goal is folded behind your definition, the first of the lesson's two reasons. Open it with `unfold prevSlot` (lesson 07-01), then ask `exact?` again. For `bucket_le`, stay on the second rung: the conclusion `key % capacity ≤ key` reads "mod, at most".

### 11-03-ex2 hint 3
After `unfold prevSlot`, the lemma is `Nat.mod_lt`, and `exact Nat.mod_lt _ h` closes the goal (the `_` is the number being divided; Lean reads it off the goal). `bucket_le` is `exact Nat.mod_le key capacity`.

### 11-03-ex2 hint 4
The full solution is `solutions/chapters/11-stuck/exercises/03-ex2-the-ring-buffer-back/RingBack.lean`.

### 11-03-ex2m hint 1
`dvd_right_of_dvd_add`: if `k` divides `m` and also `m + n`, it divides what is left, `n`. `dvd_difference`: a divisor of both `m` and `n` divides `m - n`. `dvd_mul_of_dvd_of_dvd`: a divisor of a divisor of `c` divides every multiple `c * d`.

### 11-03-ex2m hint 2
The first two are one lemma each: the third rung, `exact?`, finds them, and the second rung finds the second one by its name, spelt like `Nat.dvd_add`. The last needs two steps, so `exact?` fails on it (the second reason in the lesson); climb to `apply?` and read what each suggestion leaves to prove. One suggestion leaves `a ∣ c`, which the divisibility chain of lesson 03-04 proves from `hab` and `hbc`.

### 11-03-ex2m hint 3
`exact (Nat.dvd_add_right hm).mp hmn` closes the first (`exact?` may print a line with `Nat.dvd_add_iff_right` and `.mpr` instead; either is fine). The second is `exact Nat.dvd_sub hm hn`. The third starts `have hac : a ∣ c := Nat.dvd_trans hab hbc`.

### 11-03-ex2m hint 4
The full solution is `solutions/chapters/11-stuck/exercises/03-ex2m-divisors-by-search/DivisorsBySearch.lean`.

### 11-03-st hint 1
`isMultiple k n` means `k ∣ n`. The theorem says `n * k` is a multiple of `k`, which is true for every `k` and `n`. So the teammate's conclusion, "the library has no such fact", needs another explanation.

### 11-03-st hint 2
Look at the goal the search was given in `demos/SearchFolded.lean` (anchor `f1`): it says `isMultiple`, a name that the library cannot know. This is the first reason for a failed search in the lesson: the goal is folded behind a definition. Open it with `unfold`, then search again.

### 11-03-st hint 3
`unfold isMultiple` turns the goal into `k ∣ n * k`. Then `exact?` prints a line with `Nat.dvd_mul_left`; replace the search with it.

### 11-03-st hint 4
The full solution is `solutions/chapters/11-stuck/exercises/03-st-the-folded-goal/FoldedMultiple.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 11-03 check your explanation
**A good answer, for 11-03-ex2 (the ring buffer, backwards):**

- *What I proved, and why the statement says what I meant:* "For a buffer with at least one slot, the slot before any cursor is a real slot, below `capacity`; and a key's remainder is at most the key. The first used `Nat.mod_lt`: for any `x` and any positive `y`, `x % y < y`. It fits because `prevSlot` is a remainder by `capacity`, and `h` says `capacity` is positive."
- *Which hypothesis or definition, if changed, breaks it:* "Without `h : 0 < capacity` the first theorem would claim a number below 0 when `capacity` is 0. If `prevSlot` did not end in `% capacity`, `Nat.mod_lt` would not apply."
- *What this proof does not establish:* "That `prevSlot` is the slot I wanted (one step back, wrapping round); only that it is in range. That needs a separate statement, for example that `nextSlot` undoes it."

**A good answer, for 11-03-ex2m (divisors by search):**

- *What I proved:* "Three facts about divisors on `Nat`. The last one chains `a ∣ b` and `b ∣ c` into `a ∣ c` with `Nat.dvd_trans`, then `Nat.dvd_mul_right_of_dvd` turns that into `a ∣ c * d`: from a `dvd`, divides a product with the extra factor on the right."
- *What breaks it:* "Dropping `hm` breaks the first: 2 divides `1 + 1` but not `1`. Dropping `hbc` breaks the last: 2 divides 4, yet not `3 * 1`."
- *What it does not establish:* "Anything about `Int`, or about `k ∣ m + n` without `k ∣ m`."

**A weak answer:** "I used `exact?` and it worked."

**Why it is weak:** it names a search, not a reason. It does not say which lemma closed each goal, what that lemma states, or why it fits; the search's green check is the M47 trap of the lesson.


## 11-04 · Extract a lemma: top-down with `sorry`

### 11-04-ex1 hint 1
Two lemmas of the plan are open: 2 divides `n * (n + 3)`, and 2 divides `(n + 1) * (n + 2)`. The rest of the plan already checks, so once both are proved, the main theorem is too.

### 11-04-ex1 hint 2
This is kind (d), a missing lemma: each statement is true, and `omega` cannot see inside a product. Split on which factor is even, then carry that factor of 2 out to the product, the way `two_dvd_prod` does in `examples/SixDvd.lean`.

### 11-04-ex1 hint 3
Start `have h : 2 ∣ n ∨ 2 ∣ n + 3 := by omega`, then `rcases h with h | h`. In the first case `Nat.dvd_mul_right_of_dvd h (n + 3)` closes the goal; in the second, `Nat.dvd_mul_left_of_dvd h n`. The inner pair is the same with `n + 1` and `n + 2`.

### 11-04-ex1 hint 4
The full solution is `solutions/chapters/11-stuck/exercises/04-ex1-finish-the-plan/FinishPlan.lean`.

### 11-04-ex2 hint 1
Paying a list of purchases, one after another, never leaves more in the wallet than there was at the start, for every starting balance and every list.

### 11-04-ex2 hint 2
The step is kind (d): it needs a fact about one payment that the definition of `spendAll` does not give. The step chains two inequalities: `ih` at the new balance, and the fact about one payment (your `step`). `omega` reads the facts in the context, but it does not apply a `∀` hypothesis such as `ih` to a value, so put that instance in the context first: `have h1 := ih (spend balance cost)`, then `rw [spendAll]` and `omega`. Or, after `rw [spendAll]`, close the case in one line with `exact Nat.le_trans (ih _) step`. The `nil` case is not `exact h` (there is no `h`): `rw [spendAll]`, then `omega`.

### 11-04-ex2 hint 3
The lemma is `theorem spend_le (balance cost : Nat) : spend balance cost ≤ balance`, with no hypothesis: its proof uses neither `ih` nor the rest of the list. Prove it with `by_cases hc : cost ≤ balance`, then `rw [spend, ite_eq_left hc]` in one case and `rw [spend, ite_eq_right hc]` in the other, each followed by `omega`.

### 11-04-ex2 hint 4
The full solution is `solutions/chapters/11-stuck/exercises/04-ex2-a-day-of-withdrawals/Withdrawals.lean`.

### 11-04-ex2m hint 1
Three lemmas: 2 divides `n * (n + 1) * (2 * n + 1)`, 3 divides it, and a number that 2 and 3 divide is divisible by 6. The assembly is written and checks.

### 11-04-ex2m hint 2
The last lemma is linear arithmetic with divisibility by fixed numbers, which `omega` usually proves (not always: `demos/RemainderSplit.lean` pins a true claim of this shape that it does not prove in one step). The first two are the moves of "six divides three in a row" (`examples/SixDvd.lean`): split on a remainder, then carry the factor out to the whole product. For the factor 3, split on `n`, `n + 1`, `n + 2`, as `three_dvd_prod` does; `omega` does not prove "one of `n`, `n + 1`, `2 * n + 1` is a multiple of 3" in one step (`demos/RemainderSplit.lean`).

### 11-04-ex2m hint 3
`have h : 3 ∣ n ∨ 3 ∣ n + 1 ∨ 3 ∣ n + 2 := by omega`, then `rcases h with h | h | h`. The first two cases are those of `three_dvd_prod` with `2 * n + 1` as the last factor. In the third, `have h' : 3 ∣ 2 * n + 1 := by omega` (from `h`), then `exact Nat.dvd_mul_left_of_dvd h' (n * (n + 1))`.

### 11-04-ex2m hint 4
The full solution is `solutions/chapters/11-stuck/exercises/04-ex2m-six-divides-the-square-sum/SixDividesSquares.lean`.

### 11-04-st hint 1
Lean stops at the assembly, the last theorem, before any lemma is proved. Its message names one argument of the assembly: that argument's lemma is the one that does not fit.

### 11-04-st hint 2
Read the two types in the message, "has type" and "is expected to have type", symbol by symbol. They describe the same number. What differs is how the product is grouped. The two products are not definitionally equal: no unfolding turns one grouping into the other (lesson 11-03), so the argument does not fit; regrouping needs a lemma.

### 11-04-st hint 3
The argument in the message is `four_dvd_prod4 n`. Its lemma should conclude with the expected type.

### 11-04-st hint 4
The protected answers are `solutions/chapters/11-stuck/exercises/04-st-the-plan-that-does-not-fit/ANSWERS.toml`, and the model answer is its `EXPLAIN.md`.

### 11-04 check your explanation
**A good answer, for 11-04-ex2 (a day of withdrawals):**

- *What I proved, and why the statement says what I meant:* "For every balance and every list of purchases, `spendAll balance costs ≤ balance`: a day of payments never leaves the wallet with more than it started with. The induction generalizes `balance`, because `spendAll` calls itself with the balance after one payment. Its step rests on a lemma about one payment, `spend_le`, which I stated with no hypothesis because its proof needs none."
- *Which hypothesis or definition, if changed, breaks it:* "If `spend` added the cost instead of subtracting it, `spend_le` would fail at a balance of 1 and a cost of 1 (the guard pays, and the wallet ends at 2), and so would the theorem. Stating `spend_le` with the hypothesis `cost ≤ balance` would not break the claim, but the lemma would no longer fit the step, which has no such fact."
- *What this proof does not establish:* "How much is spent, or which purchases are refused: a `spend` that refused every payment satisfies it too."

**A good answer, for 11-04-ex2m (six divides the square sum):**

- *What I proved:* "6 divides `n * (n + 1) * (2 * n + 1)` for every `n`, from three lemmas: 2 divides it, 3 divides it, and 2 and 3 give 6. Writing the plan first showed that the lemmas fit together before I proved any of them."
- *What breaks it:* "Replace `2 * n + 1` by `2 * n + 3`, and 3 no longer divides the product: at `n = 1` it is 1 · 2 · 5 = 10."
- *What it does not establish:* "That the product divided by 6 is the sum of the first `n` squares. That is a different theorem."

**A weak answer:** "I replaced each sorry with a proof and the check passed."

**Why it is weak:** it describes the editing, not the claim; it does not say what the plan showed before any lemma was proved, and it says nothing about what the theorem leaves out.

## 11-05 · Strengthen the statement

### 11-05-ex1 hint 1
`steps3 n` is the counter after `n` moves: 1, 4, 7, 10, …. First prove its exact value, `3 * n + 1`. Then the claim, that it never shows 3, should follow from that value alone.

### 11-05-ex1 hint 2
In the `succ` case the goal mentions `steps3 (k + 1)`, while `ih` talks about `steps3 k`. To `omega` those are two unrelated unknowns, so first open one step of the definition: rewrite with `steps3` itself, as lesson 11-01 rewrote with `refund`. For g2, put the exact value into the context with `have`.

### 11-05-ex1 hint 3
g1 is `rw [steps3]`, then `omega`. g2 is `have h := steps3_eq n`, then `omega`.

### 11-05-ex1 hint 4
The full solution is `solutions/chapters/11-stuck/exercises/05-ex1-carry-the-exact-value/StepsOfThree.lean`.

### 11-05-ex2 hint 1
Every job added is either printed or still waiting: that is `printed_add_waiting`. Prove it for every run, one event at a time, then get `printed ≤ added` from it.

### 11-05-ex2 hint 2
Each GAP is one step of the run: the goal mentions `run (e :: es)` and `ih` mentions `run es`. `simp only [run, step]` opens one step and reads the fields out of the updated record; in the print case, also give `simp only` the fact that picks the branch of the `if` (`ite_eq_left h` when `h` proves the condition, `ite_eq_right h` when `h` refutes it). After that the goal is linear arithmetic about the fields, and `ih` is in the context.

### 11-05-ex2 hint 3
g1: `simp only [run, step]`, then `omega`. g2: `simp only [run, step, ite_eq_left h]`, then `omega`. g3: the same with `ite_eq_right h`. g4: `have h := printed_add_waiting es`, then `omega`.

### 11-05-ex2 hint 4
The full solution is `solutions/chapters/11-stuck/exercises/05-ex2-the-print-queue/PrintQueue.lean`.

### 11-05-ex2m hint 1
`sumEven n` is 2 + 4 + ⋯ + 2n. The stronger claim says which product of consecutive numbers it is: `n * (n + 1)`. The weak claim then needs only its witness.

### 11-05-ex2m hint 2
In the step, open one step of `sumEven` and rewrite with `ih`, both with `rw`. What is left has products of sums, and `omega` treats each product as an unknown (lesson 10-02). Multiply them out with the distributive laws `Nat.add_mul` and `Nat.mul_add` (their `#check` cards are in the README), then `omega` finishes. For g2, an `∃` goal takes a witness and a proof in `⟨_, _⟩`.

### 11-05-ex2m hint 3
g1: `rw [sumEven, ih]`, then `simp only [Nat.add_mul, Nat.mul_add]`, then `omega`. g2: `exact ⟨n, sumEven_eq n⟩`.

### 11-05-ex2m hint 4
The full solution is `solutions/chapters/11-stuck/exercises/05-ex2m-the-sum-of-even-numbers/SumOfEvens.lean`.

### 11-05-ex3 hint 1
You need a property of one wallet that holds at the start, that no event can break, and that gives "checking plus savings is at most 100". The claim itself passes the first and third tests and fails the second.

### 11-05-ex3 hint 2
The claim allows `checking = 0`, `savings = 100` with 50 in transit, and `arrive` then leaves 150 in savings: it forgets the money in transit. Ask what stays the same, or only goes down, when money moves: a `send` takes `k` plus the fee out of checking and puts only `k` in transit; an `arrive` moves money from transit to savings. For the proofs: `unfold Inv` and `decide` at the start; in `inv_step`, `simp only [Inv] at h`, then one case per event, a `by_cases` on the transfer's guard, `simp only [Inv, step, ite_eq_left hk]` (or `ite_eq_right hk`), and `omega`.

### 11-05-ex3 hint 3
`Inv w` can be `w.checking + w.savings + w.inTransit ≤ 100`: everything the customer still owns is at most the deposit. The transfer's guard is `k + fee ≤ w.checking`.

### 11-05-ex3 hint 4
The full solution is `solutions/chapters/11-stuck/exercises/05-ex3-write-the-invariant/WriteTheInvariant.lean`.

### 11-05-st hint 1
Read the state at the `omega` line: one hypothesis about `departure k`, and a goal about `departure k + 5`. You are looking for a value of `departure k` that the hypothesis allows and the goal forbids.

### 11-05-st hint 2
The goal fails when `departure k + 5` is 10. Solve for `departure k`, then check it against `ih`. To see whether a run reaches that value, list a few departures: start at 2 and add 5 each time.

### 11-05-st hint 3
The bad value is 5; the departures are 2, 7, 12, …, and none is 5. For question 4, test each candidate the way you tested the original: in its step, does its hypothesis still allow a value that breaks its goal?

### 11-05-st hint 4
The answers are in `solutions/chapters/11-stuck/exercises/05-st-the-bad-state/ANSWERS.toml`. Write yours before you open it.

### 11-05 check your explanation
**A good answer, for 11-05-ex2 (the print queue):**

- *What I proved, and why the statement says what I meant:* "In every run of the queue, the jobs printed plus the jobs waiting equal the jobs added, and so no run prints more jobs than were added. Both are about every list of events from an empty queue."
- *Which hypothesis or definition, if changed, breaks it:* "If `print` printed even with nothing waiting, `printed_le_added` would fail on a run with a single print. Proving `printed_le_added` directly fails too: its hypothesis allows four added, four printed and one waiting, and one more print breaks it, though no run gets there."
- *What this proof does not establish:* "Anything about a real printer: jobs that fail, are cancelled, or arrive at the same time. The counters have no upper bound, unlike machine integers."

**A good answer, for 11-05-ex2m (the sum of even numbers):**

- *What I proved:* "2 + 4 + ⋯ + 2n = n(n + 1) for every n, so the sum is always a product of two consecutive numbers, with n as the witness."
- *What breaks it:* "Proving only the `∃` statement by induction: its hypothesis allows the sum at 1 to be 0, which is 0 · 1, and 0 + 4 is no such product."
- *What it does not establish:* "Which numbers of the form k(k + 1) are sums of even numbers for other reasons; nothing about other sequences."

**A weak answer:** "The direct proof did not work, so I proved a harder theorem instead, and it worked."

**Why it is weak:** it does not say why the stronger statement went through: its hypothesis carries the fact the step needed. It names no bad state, so it cannot tell kind (c) from a false claim (M40).

## 11-06 · Shrink the problem: long goals, fragile names and the minimal working example

### 11-06-ex1 hint 1
The step must show that the next value of the counter, the old one plus 3, still leaves remainder 1 when divided by 3. The supplied `add_three_mod` says exactly that, given a proof about the old value. To hand it that proof, a line has to write the hypothesis, and a line can write only a name you can type. (`omega` reads every hypothesis, named or not; a name is needed when a line writes the hypothesis: `exact … ih`, `have`, `show`, `rw`.)

### 11-06-ex1 hint 2
The printed state lists `n✝` and then `a✝`: the variable before the step, and the induction hypothesis about it. `rename_i` names the last inaccessible hypotheses in the order the state lists them (lesson 11-06, `demos/DaggerNames.lean`). After that, unfold one step of `steps3` with `rw` (lesson 07-02) and pass the hypothesis to `add_three_mod` with `exact`.

### 11-06-ex1 hint 3
The first line of the GAP is `rename_i k ih`. Then `rw [steps3]`, then `exact add_three_mod (steps3 k) ih`.

### 11-06-ex1 hint 4
The full solution is `solutions/chapters/11-stuck/exercises/06-ex1-name-the-daggers/NameTheDaggers.lean`.

### 11-06-ex2 hint 1
Four tracks added to a playlist that starts within the limit end within the limit, and so does any list of tracks. Each track either fits, so the playlist grows and stays within the limit, or is skipped, so it stays where it was, which was within the limit.

### 11-06-ex2 hint 2
`buildPlaylist` on a list of four tracks is four nested `addTrack` calls, and `show` accepts that form without opening a single `if` (lesson 11-06, the refund tower). `addTrack_le` closes "this `addTrack` is within the limit", but it asks for a proof that the playlist before that track is within the limit: that proof is the next `addTrack_le`, one layer in. For any list, the same chain is an induction on the tracks, for every starting total (`generalizing total`, lesson 08-04).

### 11-06-ex2 hint 3
`buildPlaylist_four`: `show addTrack (addTrack (addTrack (addTrack total a limit) b limit) c limit) d limit ≤ limit`, then `exact addTrack_le _ d limit (…)`, with three more uses inside, ending in `addTrack_le total a limit h`. `buildPlaylist_le`: `induction tracks generalizing total`, `exact h` for the empty list, and in the step `rename_i len rest ih`, then `exact ih (addTrack total len limit) (addTrack_le total len limit h)`.

### 11-06-ex2 hint 4
The full solution is `solutions/chapters/11-stuck/exercises/06-ex2-the-playlist-tower/PlaylistTower.lean`.

### 11-06-ex2m hint 1
Each claim is school parity: even plus one is odd, odd plus three is even, a multiple of 2 is even, odd plus odd is even. Written with `%`, each is linear arithmetic.

### 11-06-ex2m hint 2
`omega` proves these claims once they are written with `%` and `∣` (it usually proves linear claims with `%` and `∣` by numerals, though not always: `demos/RemainderSplit.lean`), but it does not unfold `isEven` and `isOdd`. `show` restates a goal in a form you write, and Lean checks it is the same goal. Restate the whole implication before any `intro`: in lesson 11-06's `demos/RestateEven.lean`, restating only the target after `intro h` leaves `h : isEven n`, and `omega` fails.

### 11-06-ex2m hint 3
The first GAP is `show n % 2 = 0 → (n + 1) % 2 = 1`, then `omega`. The others follow the same pattern; the last one has two hypotheses, `show m % 2 = 1 → n % 2 = 1 → (m + n) % 2 = 0`.

### 11-06-ex2m hint 4
The full solution is `solutions/chapters/11-stuck/exercises/06-ex2m-restate-the-goal/RestateTheGoal.lean`.

### 11-06-st hint 1
A name with a dagger `✝` is shown so that you can tell hypotheses apart, and refused when a line types it. A name without one can be typed.

### 11-06-st hint 2
In the first printed state, look for the one line whose name has no dagger: it was a variable of the theorem before the induction. `rename_i` names the last inaccessible hypotheses, in the order the state lists them: compare the two printed states to see which one `rename_i ih` named.

### 11-06-st hint 3
`[typable]` is the list variable that the induction did not touch. `[rename_line]` gives three names, for the three dagger names in order. For `[still_dagger]`, two names name the last two dagger names; one is left.

### 11-06-st hint 4
The protected answers are `solutions/chapters/11-stuck/exercises/06-st-which-names-can-you-type/ANSWERS.toml`, and the model explanation is `EXPLAIN.md` in the same folder.

### 11-06 check your explanation
**A good answer, for 11-06-ex2 (the playlist tower):**

- *What I proved, and why the statement says what I meant:* "A playlist that starts within its time limit stays within it after four tracks, and after any list of tracks. I restated the four-track goal as nested `addTrack` calls with `show`, so I never read the `if`s, and used the one-track lemma once per track, because each use needs the playlist before that track to be within the limit."
- *Which hypothesis or definition, if changed, breaks it:* "Without `total ≤ limit` the claims are false: a playlist that starts over the limit stays over it when every track is skipped. If `addTrack` added a track that does not fit, the one-track lemma would fail."
- *What this proof does not establish:* "Anything about a real music player, track lengths that are not whole minutes, or the order a user picks; it is about this model."

**A good answer, for 11-06-ex2m (restate the goal):**

- *What I proved:* "Four parity facts about the course's `isEven` and `isOdd`. `show` restated each goal with the definitions unfolded, hypotheses included, and `omega` proved the arithmetic with `%` and `∣`."
- *What breaks it:* "Restating only the target after `intro`: the hypothesis keeps the name `isEven n`, which `omega` cannot read. Changing `isOdd` to mean remainder 0 makes the first claim false."
- *What it does not establish:* "That these definitions match the textbook's even and odd; that is my reading of the definitions."

**A weak answer:** "`show` and `omega` closed it."

**Why it is weak:** it names the tactics and nothing they did. It does not say what was restated, why the restatement was needed, which hypothesis matters, or what the theorems are about.

## Review, Mixed item, AI item and gate

### 11-review hint 1

The teammate says the main theorem is proved and CI is green. Both can be true of a file that still rests on an unproved claim. Run `./prove check 11-review`, then `./prove axioms` on the file, and compare what each says about `refillAll_le` with what the PR description says.

### 11-review hint 2

A `sorry` makes Lean warn on the declaration whose text contains it, and only there. A theorem that uses that declaration is not proved either, and gets no warning of its own; `#print axioms` shows `sorryAx` in it (lesson 11-04). Find the `sorry` in the helper `refill_le`: what does the `have` claim, in which case of the `by_cases`, and is the claim true there?

### 11-review hint 3

The `have` is true. In the second case `hc` says that the guard of `refill` fails, so `refill` returns its second branch: `rw [refill, ite_eq_right hc]` proves `hcap`. `omega` alone cannot: it treats `refill cap tokens amount` as an atom.

### 11-review hint 4

The fixed file is `solutions/chapters/11-stuck/review/TokenRefill.lean`, and a model review comment is in `solutions/chapters/11-stuck/review/REVIEW-ANSWER.md`.

### 11-mx hint 1

`sumAcc` carries a running sum from step to step, and `total` does not. The locked statement starts the running sum at 0 and joins two lists. Two different things have to be true for it to hold: one about `sumAcc` with any starting sum, and one about `total` on a joined list.

### 11-mx hint 2

Induction on `xs` straight away gets stuck: after one charge, the running sum is no longer 0, and the induction hypothesis speaks only about a sum that starts at 0. What you carry is too weak, so prove more: a lemma about `sumAcc xs acc` for every `acc`, by an induction that generalizes `acc` (08-04, 11-05). The fact about `total` on `xs ++ ys` is a separate lemma, by induction on `xs`.

### 11-mx hint 3

The two helpers: `sumAcc xs acc = acc + total xs`, proved with `induction xs generalizing acc with`, and `total (xs ++ ys) = total xs + total ys`, proved with `induction xs with`. In each step, `show` the goal with the definitions applied, `rw` with the induction hypothesis, then `omega`. Then `sumAcc_append` is `rw` with both helpers and `omega`.

### 11-mx hint 4

The full solution is `solutions/chapters/11-stuck/exercises/mx-two-lists-one-running-sum/RunningSum.lean`, with `EXPLAIN.md` beside it.

### 11-ai1 hint 1

The assistant says it fixed a timeout and that the file builds. Both are claims to check. Run `./prove check 11-ai1`: what does it flag, and on which lines? Then read the raw error the proof gives without the options.

### 11-ai1 hint 2

Without the options, `simp only [invoiceNo]` stops at Lean's recursion limit (`maxRecDepth`), not at a heartbeat timeout: `demos/InvoiceUnraised.lean` pins the message for this invoice. The proof unfolds `invoiceNo` once per invoice, 3000 times; the same demo shows that raising `maxRecDepth` alone lets that finite work finish, so turning off the heartbeat budget changed nothing. A proof that works for every invoice at once does not need any of it: state the general fact for every `n` and prove it by induction (lesson 11-04 extracts a lemma the same way).

### 11-ai1 hint 3

The evidence for your verdict is in `demos/InvoiceUnraised.lean`: the unraised error, and `invoice_3000_depth_only`, which builds with `maxRecDepth` alone. For the repair, in `helpers`: `theorem invoiceNo_eq (n : Nat) : invoiceNo n = 1000 + 3 * n`, by `induction n with`. In the step, `show invoiceNo k + 3 = 1000 + 3 * (k + 1)` and `omega`. Then the proof of `invoiceNo_3000` is `rw [invoiceNo_eq]`.

### 11-ai1 hint 4

The repaired file is `solutions/chapters/11-stuck/ai/1-maxheartbeats/InvoiceNumbers.lean`, and the verdict with its evidence is in `ANSWER.md` beside it.

### 11-gate hint 1

Three parts, each stuck. For each, first ask whether the theorem is false: look for inputs that meet every hypothesis and break the conclusion. Small garages are enough: a capacity of 0, 1 or 5, empty, full and over-full. Write your letter in `ANSWERS.toml` before you change anything.

### 11-gate hint 2

Part 1: try a full garage in `admitCar_le`. If the code lets a car into a full garage, the fault is in the code (kind a), and the locked statements stay. Part 2: an over-full count breaks the teammate's claim, and `spaceLeft` does what a garage should there, so the statement is what is wrong (kind b): it is missing a hypothesis. Part 3: the statement is true, and `omega` is stuck because it knows nothing about `admitMany capacity n`, a term no statement of yours carries; the missing piece is a fact about that term (kind d).

### 11-gate hint 3

Part 1: the guard of `admitCar` should be `cars < capacity`; then `by_cases hc : cars < capacity`, `rw [admitCar, ite_eq_left hc]` or `rw [admitCar, ite_eq_right hc]`, and `omega`. Part 2: prove `space_claim_neg` at `6 5`; `spaceSpec` adds `x.1 ≤ x.2 →` to the claim. Part 3: the missing lemma is `admitMany capacity n ≤ capacity`. State it in `helpers` or with `have`, and prove it by `induction n with` and the same case split on the guard of `admitCar`; then `unfold spaceLeft` and `omega`.

### 11-gate hint 4

The reference is `solutions/chapters/11-stuck/gate/Garage.lean`, and the triage letters are in `solutions/chapters/11-stuck/gate/ANSWERS.toml`. Six ways to cheat that the grader catches, each with the reason it fails, are under `solutions/chapters/11-stuck/gate/cheats/`.

### 11-gate paper rubric

1. **Prose induction (4 points).** One point each: the base case says that no car has entered, so the count is 0, which is at most `c`; the step names its assumption `admitMany c n ≤ c` and its target `admitCar (admitMany c n) c ≤ c`; the case with a free space (`admitMany c n < c`) gives one more car, so `admitMany c n + 1 ≤ c`; the full case returns the count unchanged, which is at most `c` by the assumption, and the answer says that this is where the assumption is used.
2. **Why the first attempt was stuck, and the kind (3 points).** `omega` treated `admitMany capacity n` as an atom; its message allows that atom to be larger than `capacity`, where truncated subtraction makes `capacity - admitMany capacity n` zero and the equation false; no garage reaches such a count, because `admitMany` never passes the capacity. The kind is (d), by the criterion of lesson 11-01: the over-permissive thing was a term `omega` knows nothing about, not a statement the proof carried (no induction hypothesis or invariant was in play), and the repair supplies a fact about that term without changing the theorem. That the fact needs its own induction does not make it (c). A weak answer says "omega cannot do it" without naming the atom, or names the kind without the criterion.
3. **One sentence per part (3 points).** Part 1: a full garage (for example 5 cars in 5 spaces) meets `h` and the teammate's `admitCar` lets a sixth car in, which no garage should do: kind (a). Part 2: an over-full count (for example 6 cars, 5 spaces) breaks the claim, and `spaceLeft` correctly reports no free space there: kind (b). One point each for the input and the reading of the code there; one point for naming both kinds.

A strong answer quotes the stuck goal and `omega`'s message from the Infoview rather than retyping a guess.

### 11-gate-twin hint 1

Three parts, each stuck. For each, first ask whether the theorem is false: look for inputs that meet every hypothesis and break the conclusion. Try a range written backwards, a bin smaller than one load, and a request that costs more than the bucket holds with a reserve of 0. Write your letter in `ANSWERS.toml` before you change anything.

### 11-gate-twin hint 2

Part 1: a range written backwards breaks the teammate's claim, and `mid` does the midpoint arithmetic right there, so the statement is missing a hypothesis (kind b). Part 2: the statement is true; `omega` treats `loadsIn cap n` as an atom it knows nothing about, and the missing piece is a fact about that term (kind d). Part 3: with truncated subtraction, `remaining - cost` is 0 when the cost is larger than the bucket, and a reserve of 0 is always at most 0. If the code approves such a request, the fault is in the code (kind a).

### 11-gate-twin hint 3

Part 1: prove `mid_claim_neg` at `2 0`; `midSpec` adds `x.1 ≤ x.2 →` and asks for both bounds, joined by `∧`. Part 2: the missing lemma is `loadsIn cap n ≤ cap`, by `induction n with` and a case split on the guard of `addLoad`; then `unfold room` and `omega`. Part 3: the guard should be `cost + reserve ≤ remaining`; then `rw [chargeWithReserve, ite_eq_left h]` and `omega`, and in `charge_refused` a `by_cases` on the guard.

### 11-gate-twin hint 4

The reference is `solutions/chapters/11-stuck/gate/twin/Buckets.lean`, and the triage letters are in `solutions/chapters/11-stuck/gate/twin/ANSWERS.toml`; six caught ways to cheat are under `solutions/chapters/11-stuck/gate/twin/cheats/`.

### 11-gate-twin paper rubric

1. **Prose induction (4 points).** One point each: the base case says that no load was offered, so the level is 0, which is at most `c`; the step names its assumption `loadsIn c n ≤ c` and its target `addLoad (loadsIn c n) c ≤ c`; the case where the load fits (`loadsIn c n + 3 ≤ c`) gives a level of `loadsIn c n + 3`, at most `c` by that very case; the held-back case returns the level unchanged, at most `c` by the assumption, and the answer says that this is where the assumption is used.
2. **Why the first attempt was stuck, and the kind (3 points).** `omega` treated `loadsIn cap n` as an atom; its message allows it to be larger than `cap`, where truncated subtraction makes the room zero and the equation false; no bin reaches such a level, because a load that does not fit is held back. The kind is (d), by the criterion of lesson 11-01: the over-permissive thing was a term the tactic knows nothing about, not a statement the proof carried, and the repair supplies a fact about that term; that the fact needs its own induction does not make it (c). A weak answer says only "omega failed", or names the kind without the criterion.
3. **One sentence per part (3 points).** Part 1: the range from 2 to 0 breaks the claim (`mid 2 0` is 1), and `mid` does what the midpoint arithmetic says: kind (b). Part 3: a request of 7 tokens from a bucket of 5 with no reserve meets `h` of `charge_refused`, and the teammate's code approves it and empties the bucket: kind (a). One point each for the input and the reading of the code; one point for naming both kinds.
