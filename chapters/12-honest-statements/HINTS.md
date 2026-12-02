<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 12 · Statements that say what you mean, and what Lean actually checked

Four hints for every exercise, the review, the three AI items, the mixed item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the check the item is about (a wrong answer to reject, a witness, a guard hypothesis, a rung of the trust ladder, an audit question) and the move that settles it.
- **Hint 3** gives the first line, the key value or the command whose output is the evidence.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

Each lesson also has a "check your explanation" section: a good answer and a weak answer to the three EXPLAIN IT prompts in `NOTES.md`, and why the weak one is weak. Each gate has a rubric for its paper item. You grade your own notes; nobody else does. Write yours before you read these.

## 12-01 · A proof is only as good as its statement

<!-- Owner: the 12-01 lesson builder. Write every heading below; keep this order. -->

### 12-01-ex1 hint 1
`zeroSort` returns as many zeros as its input has elements. `zeroSort_sorted_length`: for every list, that output is sorted and has the input's length. `zeroSort_not_sortsTo`: the claim "`zeroSort` sorts every list", written with `SortsTo`, is false.

### 12-01-ex1 hint 2
The first theorem holds for every list, so you need an argument that covers all of them: unfold the definitions until `simp` can see `List.replicate`, whose length it knows, and a list of equal values, which is sorted. The second is a kill. Copy the shape of `mySort_wrong_length`: assume the claim for every list, use it at one input, and show what it says there is false. Choose an input on which `zeroSort` is wrong: on `[]`, or on a list of zeros, it is right, and nothing is false.

### 12-01-ex1 hint 3
`zeroSort_sorted_length`: `unfold Sorted zeroSort`, then `simp`. `zeroSort_not_sortsTo`: `intro h`, then `have h1 := h [1]`, then unfold `SortsTo` and `Sorted` inside `h1` before `contradiction`. Without that unfold, `contradiction` cannot see inside `SortsTo`, and Lean says:

```text
error: Tactic `contradiction` failed
```

### 12-01-ex1 hint 4
The full solution is `solutions/chapters/12-honest-statements/exercises/01-ex1-the-zero-sort/ZeroSort.lean`.

### 12-01-ex2 hint 1
Write `UniqueSortsTo xs ys` so that it holds when `ys` is `[1, 2, 3]` and `xs` is `sample`, and fails for each wrong output in the `kills_…` theorems. Then prove each locked theorem about your statement.

### 12-01-ex2 hint 2
Read each wrong output as a clause you need. `[1, 1, 2, 3]` repeats a value, so "increasing" must be strict. `[1, 2, 3, 4]` has a value the input does not have: "nothing else". `[]` and `[1, 3]` miss values: "each value of `xs`", every one of them, not only some. `[3, 2, 1]` is out of order. Join the clauses with `∧`, and write each membership clause as `∀ x ∈ xs, …`, bounded by a list, so that `decide` can check it; `∀ x : Nat, …` has no decision procedure. If a kill will not go through, decide which wrong output your statement still accepts, and add the clause that rejects it.

### 12-01-ex2 hint 3
The first clause is `ys.Pairwise (· < ·)`: every element is less than every element after it, which rules out repeats too. The other two are "every `x` in `xs` is in `ys`" and the same with the lists swapped, written `∀ x ∈ xs, x ∈ ys`. Each proof about concrete lists is `unfold UniqueSortsTo`, then `decide`; each proof about every `n` is `unfold UniqueSortsTo`, then `simp`.

### 12-01-ex2 hint 4
The full solution is `solutions/chapters/12-honest-statements/exercises/01-ex2-unique-values/UniqueValues.lean`.

### 12-01-ex2m hint 1
Write `CoversEvens f`: every even number is an output of `f`. Then prove that it holds for `double` and every `subtractC c`, and fails for `quadruple`, `shiftDouble`, every `shiftBy c`, every `capAt k` and every `skipAt k`.

### 12-01-ex2m hint 2
"`f` reaches `m`" is `∃ n, f n = m`. "For every even `m`" is `∀ m, 2 ∣ m → …`. A statement about the outputs, "every output is even" (`∀ n, 2 ∣ f n`), is a different statement: `quadruple` satisfies it, so you cannot prove `kills_quadruple` with it. To accept a function, take an even `m` and name the `n` that reaches it. To reject one, use the statement at the even number the function misses.

### 12-01-ex2m hint 3
The statement has the shape `∀ m, 2 ∣ m → ∃ n, …`. `holds_ref` starts `intro m hm`, then `obtain ⟨k, hk⟩ := hm` (so `hk : m = 2 * k`), then `exists k`. `kills_quadruple` starts `intro h`, then `obtain ⟨n, hn⟩ := h 2 (by decide)`; unfold `quadruple` in `hn` and let `omega` find the clash. For `holds_family`, the input that reaches `m` is `m + c`. For `kills_cap`, the even number `capAt k` misses is `2 * k + 2`, and `(by omega)` proves that it is even. `kills_skip` uses the same number; after `unfold skipAt at hn`, write `by_cases hk : n ≤ k`, then `simp [hk] at hn` and `omega` in each case.

### 12-01-ex2m hint 4
The full solution is `solutions/chapters/12-honest-statements/exercises/01-ex2m-covers-the-evens/CoversEvens.lean`.

### 12-01-st hint 1
Find the goal of `zeroSort_sortsTo` that no step could close, because it is false for some list, and a value that shows it.

### 12-01-st hint 2
After `refine ⟨?_, ?_, ?_⟩` the three goals are the three clauses of `SortsTo`: sorted, same length, same counts. A bullet whose `simp` closes its goal was working on a true goal. The `sorry` is where the attempt stopped, not where it went wrong.

### 12-01-st hint 3
Look at the goal before `intro x hx` (`t5`): it is about `List.count`. With `xs = [3]`, the hypothesis `hx : x ∈ [3]` leaves only one possible `x`. How often does it occur in `[0]`, and in `[3]`?

### 12-01-st hint 4
The protected answers are in `solutions/chapters/12-honest-statements/exercises/01-st-where-it-got-stuck/ANSWERS.toml`, with the reasoning in `EXPLAIN.md` beside it.

### 12-01 check your explanation
**A good answer, for 12-01-ex2 (each value once):**

- *What I proved, and why the statement says what I meant:* "`UniqueSortsTo xs ys` says `ys` is strictly increasing, holds every value of `xs`, and holds nothing else. It accepts `[1, 2, 3]` for `sample`, and each clause rejects a wrong answer: strictness rejects `[1, 1, 2, 3]`, 'nothing else' rejects `[1, 2, 3, 4]`, 'every value of `xs`' rejects `[]`, and strictness rejects `[3, 2, 1]` as well."
- *Which hypothesis or definition, if changed, breaks it:* "Writing `≤` for `<` breaks `kills_repeats`: the honest insertion sort's output then passes. Dropping 'nothing else' breaks `kills_extra`."
- *What this proof does not establish:* "That any function computes such a list, or that the statement rejects every wrong answer. The kills test five wrong outputs on one input and three families."

**A good answer, for 12-01-ex2m (covers the evens):**

- *What I proved:* "`CoversEvens f` says every even `m` is `f n` for some `n`: the image of `f` contains the evens. It holds for `double` and every `subtractC c`; it fails for `quadruple` at 2, for `shiftDouble` and every `shiftBy c` at 0, and for every `capAt k` and `skipAt k` at `2 * k + 2`."
- *What breaks it:* "Writing it about outputs instead, `∀ n, 2 ∣ f n`, accepts `quadruple`, and `kills_quadruple` can no longer be proved. Writing a finite list of targets, such as 'reaches 0 and 2', breaks `kills_cap` at `k = 1`; adding 'and has no largest output' still breaks `kills_skip` at `k = 1`."
- *What it does not establish:* "That the image is exactly the evens: `subtractC c` reaches odd numbers too, and the statement neither asks nor forbids it."

**A weak answer:** "My statement is right because every theorem about it is proved and Lean shows no warning."

**Why it is weak:** it repeats the reasoning this lesson takes apart. A proved theorem says the statement holds where it was tested; the answer names no wrong answer the statement rejects, and no clause whose removal would let one through.

## 12-02 · Vacuity and witnesses

<!-- Owner: the 12-02 lesson builder. Write every heading below; keep this order. -->

### 12-02-ex1 hint 1
Two checks on new rules. First, name one rate and one burst that make all four rules true at the same time. Second, show that no rate and burst make the variant's three rules true.

### 12-02-ex1 hint 2
The first is an `∃` statement: you prove it by supplying the values and a proof of the rules at those values, as `cap500_witness` does. The second is a refutation: its conclusion is `False`, so after `intro` the three rules are hypotheses and `omega` looks for the clash among them, as in `cap80_clash`.

### 12-02-ex1 hint 3
For the witness, try a rate of 60: the burst must then be at least 180 and at most 200. Write `⟨60, 180, by decide⟩`. For the clash, start with `intro rate burst hMin hBurst hCap`.

### 12-02-ex1 hint 4
The full solution is in `solutions/chapters/12-honest-statements/exercises/02-ex1-find-a-witness/Witnesses.lean`.

### 12-02-ex2 hint 1
First show that the teammate's three rules cannot all hold for any pool. Then show that, on the bigger machine, the pool has at most 16 workers and at least 40 cores. Last, write the witness: `pool_fits` applied to one pool that meets the corrected rules.

### 12-02-ex2 hint 2
Both are linear arithmetic about two natural numbers: `omega`'s territory. For the clash the conclusion is `False`, so `omega` has to find a contradiction among the rules alone. For `pool_fits` it needs the rules to rule out every pool that breaks either bound.

### 12-02-ex2 hint 3
The two proofs are one line each: `omega`. If you want to see the clash on paper first: 10 workers at 4 cores each need 40 cores, and the machine has at most 32. The witness's statement `(10 : Nat) ≤ 16 ∧ 40 ≤ 40` names the pool: write `pool_fits 10 40 (by decide) (by decide) (by decide)`.

### 12-02-ex2 hint 4
The full solution is in `solutions/chapters/12-honest-statements/exercises/02-ex2-worker-pool/WorkerPool.lean`.

### 12-02-ex2m hint 1
First show that no natural number is both a multiple of 3 and leaves remainder 7 on division by 15. Then show that a multiple of 3 that leaves remainder 1 on division by 5 leaves remainder 6 on division by 15. Last, write the witness: the corrected lemma applied to one number that meets both hypotheses.

### 12-02-ex2m hint 2
`omega` handles `k ∣ n` and `n % k` when `k` is a numeral: it introduces a new variable for the quotient and works with the resulting equations and inequalities. For the clash the conclusion is `False`, so the two hypotheses alone must contradict each other.

### 12-02-ex2m hint 3
The two proofs are one line each: `omega`. On paper: `15 * k + 7` leaves remainder 1 on division by 3, because 15 is a multiple of 3. The witness's statement `6 % 15 = 6` names the number: write `remainders_fixed 6 (by decide) (by decide)`.

### 12-02-ex2m hint 4
The full solution is in `solutions/chapters/12-honest-statements/exercises/02-ex2m-remainders-that-clash/Remainders.lean`.

### 12-02-st hint 1
Three tasks: find the first step after which the goal is `False`, name the hypothesis the proof never uses, and prove that the two clashing hypotheses give `False` on their own.

### 12-02-st hint 2
Step through the proof with `./prove goals` or the Infoview and read the line under the hypotheses after each step. For the linter question, look at which hypothesis the conclusion is about, and ask whether any step needed it.

### 12-02-st hint 3
The goal changes to `False` at `exfalso`; write that step's anchor. The refund rule is the hypothesis no step needs. For the proof, one line: `omega`.

### 12-02-st hint 4
The answers are in `solutions/chapters/12-honest-statements/exercises/02-st-a-proof-about-nobody/ANSWERS.toml`, and the proof is in `NobodysRefund.lean` in the same folder.

### 12-02-ex3 hint 1
First show that no value of `BadLimiterConfig` exists: from any configuration, derive `False`. Then build one value of `GoodLimiterConfig` whose burst is more than twice its rate.

### 12-02-ex3 hint 2
A structure value carries its fields, and `cfg.hMin` is the proof stored in the field `hMin`. `omega` does not look inside `cfg`, so put each proof field into the context with `have` first. For the existence statement, the anonymous constructor builds both the configuration and the pair: the outer brackets hold the value and the proof of the strict inequality.

### 12-02-ex3 hint 3
Start the first proof with `have hMin := cfg.hMin`, and do the same for `hBurst` and `hCap`. For the second, a rate of 50 and a burst of 120 work: `exact ⟨⟨50, 120, by decide, by decide, by decide⟩, by decide⟩`.

### 12-02-ex3 hint 4
The full solution is in `solutions/chapters/12-honest-statements/exercises/02-ex3-configs-as-structures/LimiterConfig.lean`.

### 12-02 check your explanation
**What I proved, and why the statement says what I meant.** Good: "The three pool rules cannot all hold: ten workers need at least 40 cores and the machine has at most 32, so `pool_rules_clash` proves `False` from them. With the cap at 64, `pool_fits` proves the pool has at most 16 workers and at least 40 cores, and its witness at 10 workers and 40 cores shows the corrected rules describe at least one pool, so the theorem is about something." Weak: "I proved the pool theorems with omega."

**Which hypothesis or definition, if changed, breaks it.** Good: "Lowering the cap back to 32 makes the corrected rules clash again: `pool_fits` still builds, but the witness fails, because 40 cores break the cap. Removing `hMin` breaks the second half of `pool_fits`, since with no minimum the pool could have one worker and four cores." Weak: "Changing any number breaks it."

**What this proof does not establish.** Good: "The witness checks one pool by `decide`, so it trusts the kernel's evaluation of a closed statement. It shows the rules are consistent, not that they are the rules the service needs: a cap of 5,000 would have a witness too. A missing linter warning would not have shown consistency either." Weak: "It proves the pool configuration is correct."

The weak answers name the tool or claim more than the proof gives: they never say what the witness covers, and "correct" hides the gap between consistent rules and the rules you meant.

## 12-03 · Junk values

<!-- Owner: the 12-03 lesson builder. Write every heading below; keep this order. -->

### 12-03-ex1 hint 1
Two statements about `withdraw`. First, with the guard `amt ≤ bal`, taking `amt` from `bal` lowers the balance by exactly `amt`. Second, without the guard that claim fails for at least one pair of numbers.

### 12-03-ex1 hint 2
The first is the worked `withdraw_conserves` with a different equation: replace `withdraw` by its body so that `omega` sees the subtraction, then let `omega` use the guard. If you skip the unfolding, `omega` treats `withdraw bal amt` as an unknown number and fails. The second is a refutation: assume the claim for every pair (`intro h`), take one instance where the subtraction hits its junk value, and let `contradiction` see that the instance is false.

### 12-03-ex1 hint 3
The first proof is two lines, `unfold withdraw` then `omega`. The second starts `intro h` and then `have h1 := h 20 100`: an overdraft, where `withdraw` stops at 0.

### 12-03-ex1 hint 4
The full solution is `solutions/chapters/12-honest-statements/exercises/03-ex1-guard-the-withdrawal/GuardedWithdraw.lean`.

### 12-03-ex2 hint 1
`tryWithdraw` pays out the new balance when there is enough money and returns `none` otherwise. Prove each half: with `amt ≤ bal` the result is `some (bal - amt)`, and with `bal < amt` it is `none`.

### 12-03-ex2 hint 2
Each theorem is about one branch of the `if` in `tryWithdraw`, and its hypothesis is the guard that picks the branch. `simp` with the definition's name unfolds it, and given the guard as well it picks the branch for you. For the refusal, `by_cases` on the condition of the `if` gives two cases: in one, the condition contradicts `h`; in the other, `simp` with the case hypothesis picks the `else` branch.

### 12-03-ex2 hint 3
`tryWithdraw_pays` is one line: `simp [tryWithdraw, h]`. `tryWithdraw_refuses` starts `unfold tryWithdraw`, then `by_cases hle : amt ≤ bal`. If `simp [tryWithdraw]` leaves a goal, read it: it is often the guard itself, which a hypothesis or `omega` closes.

### 12-03-ex2 hint 4
The full solution is `solutions/chapters/12-honest-statements/exercises/03-ex2-refuse-or-pay/TryWithdraw.lean`.

### 12-03-ex2m hint 1
Three statements. `gap` is not a distance: some pair of different numbers has `gap` 0. `dist` is 0 only for equal numbers. And `dist` obeys the triangle inequality.

### 12-03-ex2m hint 2
The first is a refutation: assume the law for every pair (`intro h`), apply it at a pair where `a - b` hits its junk value 0 although `a` and `b` differ, and show the result is false. The other two are statements about truncated subtraction, which `omega` handles once `dist` is replaced by its body; when the definition sits in a hypothesis, unfold it there.

### 12-03-ex2m hint 3
For `gap_not_distance`, use `have h1 := h 3 5`, then `unfold gap at h1`, then `omega`. For `dist_eq_zero`, the definition is inside `h`: `unfold dist at h`, then `omega`. For `dist_triangle`, `unfold dist`, then `omega`.

### 12-03-ex2m hint 4
The full solution is `solutions/chapters/12-honest-statements/exercises/03-ex2m-a-distance-on-nat/NatDistance.lean`.

### 12-03-st hint 1
The goal after `unfold averageOf` compares 5 with a quotient. Work out what that quotient is for the empty list, then decide whether the hypothesis `h` can ever fail, then name the input the general claim must exclude.

### 12-03-st hint 2
The empty list's sum and length are both 0, and division by 0 returns a junk value. `h` says something about every member of the empty list; recall from 12-02 what such a statement says when there are no members.

### 12-03-st hint 3
The right side is a division of 0 by 0. A statement about all members of the empty list holds vacuously. The guard says that `xs` is not the empty list.

### 12-03-st hint 4
The protected answers, with every accepted form, are in `solutions/chapters/12-honest-statements/exercises/03-st-the-empty-average/ANSWERS.toml`.

### 12-03 check your explanation
**A good answer, for 12-03-ex2 (refuse or pay):**

- *What I proved, and why the statement says what I meant:* "`tryWithdraw` pays out the new balance when the amount is at most the balance, and returns `none` when it is more. With the soundness theorem from 12-01, that is everything a withdrawal should do: it never returns a wrong balance, and it pays exactly when it can. The guard lives in the type: a refusal is `none`, never a junk balance of 0."
- *Which hypothesis or definition, if changed, breaks it:* "Dropping `h` from `tryWithdraw_pays` makes it false at an overdraft, where the result is `none`. Replacing `tryWithdraw` by a version that returns `some (bal - amt)` always, the truncating `withdraw` in disguise, breaks `tryWithdraw_refuses` at 20 and 100."
- *What this proof does not establish:* "Anything about two withdrawals at once, about the bank's ledger, or about what the caller does with `none`. The witnesses check one paying and one refusing input."

**A good answer, for 12-03-ex2m (a distance on Nat):**

- *What I proved:* "`dist a b = (a - b) + (b - a)` is 0 only when `a = b`, and it obeys the triangle inequality; with the worked symmetry and `dist a a = 0`, those are the metric laws on ℕ. The plain difference `gap` is not a distance: at 3 and 5 it is the junk value 0."
- *What breaks it:* "Using one truncated difference instead of the sum: `gap` breaks the first law exactly at the inputs where it truncates."
- *What it does not establish:* "Anything about `Int` or ℝ, where subtraction does not truncate; and the witness checks one pair, 4 and 4."

**A weak answer:** "Lean proved the withdrawal is correct, so junk values are no longer a problem."

**Why it is weak:** it names no statement. The proofs cover the inputs their hypotheses allow, `amt ≤ bal` or `bal < amt`, and the answer does not say which hypothesis carries the guard or what happens without it. A good answer applies the paper-reading rule at the junk input: what the statement says there, what its paper reading says, and whether the result is false, misleading or harmless. "Correct" also claims more than the theorems state: nothing here is about concurrency or the caller.

## 12-04 · Mutants and kills

<!-- Owner: the 12-04 lesson builder. Write every heading below; keep this order. -->

### 12-04-ex1 hint 1
Write `spec f`: for every `n`, `f n` is the result of rounding `n` to the nearest multiple of 10, with halves going up. Keep the teammate's two clauses and add what they miss. Then prove `spec roundToTen`.

### 12-04-ex1 hint 2
The teammate's clauses bound the result from above only: `f n ≤ n + 5`. `roundDown` stays below `n`, so it passes. A correct result is never more than 4 below `n` (14 rounds to 10), and at a half it goes up (15 rounds to 20, not 10). Write a lower bound that allows 14 ↦ 10 and rejects 15 ↦ 10. The proof splits on the `if` in `roundToTen`: `split` gives one goal per branch.

### 12-04-ex1 hint 3
The new clause is `n < f n + 5`. The proof is `intro n`, then `unfold roundToTen`, then `split <;> omega`.

### 12-04-ex1 hint 4
The full solution is `solutions/chapters/12-honest-statements/exercises/04-ex1-round-to-ten/RoundToTen.lean`.

### 12-04-ex2 hint 1
Write `spec f`: for every `s`, the pair `f s` is `s` written as whole minutes and leftover seconds. It must be true for `toMinSec` and false for each wrong splitter the check tries.

### 12-04-ex2 hint 2
Start with the teammate's clause, `60 * (f s).1 + (f s).2 = s`, and run the check. It names the version that survives: every second in the leftover and no minutes. What does a correct leftover never reach? Add that clause with `∧`. If a clause you add makes `spec_ref` fail, the clause is false for `toMinSec` too: weaken it.

### 12-04-ex2 hint 3
The second clause is `(f s).2 < 60`. The proof is `intro s`, then `unfold toMinSec`, then `omega`; `omega` knows how `/` and `%` by a number behave.

### 12-04-ex2 hint 4
The full solution is `solutions/chapters/12-honest-statements/exercises/04-ex2-minutes-and-seconds/MinSec.lean`.

### 12-04-ex2m hint 1
Write `Divides a b`, "`a` divides `b`", without `∣`. Then prove each locked theorem: it holds for 3 and 12, for any `a` and 0, and for `a` and any `a * k`; it fails for 3 and 7, for 12 and 3, for 0 and 5, and for 2 and any odd number.

### 12-04-ex2m hint 2
"`a` divides `b`" means `b` is `a` times some natural number. That is an `∃`. Read each theorem as a test of your definition: `holds_zero` rejects "times some positive number", and `kills_reversed` rejects the arguments the wrong way round. To prove an `∃`, name the number with `exists`; to refute one, open it with `obtain` and let `omega` find the clash.

### 12-04-ex2m hint 3
The definition is `∃ k, b = a * k`. `holds_ref` is `unfold Divides`, then `exists 4`. `kills_m1` is `unfold Divides`, `intro h`, `obtain ⟨k, hk⟩ := h`, `omega`. `holds_family` names `k`; `holds_zero` names `0`; `kills_zero_five` has the same shape as `kills_m1`.

### 12-04-ex2m hint 4
The full solution is `solutions/chapters/12-honest-statements/exercises/04-ex2m-divides-from-scratch/DividesDef.lean`.

### 12-04-st hint 1
Two kill attempts use the same input, `(2, [1, 3])`. Find which one closes, what `h1` becomes in the one that does not, which statement `dropsSmaller` survives, and whether it ever differs from `orderedInsert` on a sorted list.

### 12-04-st hint 2
Compute `dropsSmaller 2 [1, 3]` by hand: `2 ≤ 1` is false, so the second branch runs, and it does not keep `1`. Then read each `h1` at that output. A hypothesis that `simp` turns into `False` closes the goal; one it turns into `True` says nothing, and the goal stays.

### 12-04-st hint 3
At `a3` the goal of `kill_by_length` closes. At `b3`, `h1` is the count statement at that input, which holds. A mutant survives a statement when the statement holds for it at every input; here the lost element is never the inserted value. For the last question, compare `dropsSmaller 2 [1, 3]` with `orderedInsert 2 [1, 3]`.

### 12-04-st hint 4
The protected answers are in `solutions/chapters/12-honest-statements/exercises/04-st-who-survives/ANSWERS.toml`, with the reasoning in `EXPLAIN.md` beside it.

### 12-04 check your explanation
**A good answer, for 12-04-ex2 (minutes and seconds):**

- *What I proved, and why the statement says what I meant:* "`spec f` says that for every `s`, 60 times the minutes plus the seconds gives back `s`, and the seconds are fewer than 60. Exactly one pair does both, the one division with remainder gives, so the statement pins down the answer without saying how to compute it. I proved it for `toMinSec`, and the check found it false for every wrong splitter it tried."
- *Which hypothesis or definition, if changed, breaks it:* "Drop `(f s).2 < 60` and `(0, s)` survives: every second in the leftover still adds up to `s`. Change 60 to 100 in the statement and `spec_ref` fails at `s = 60`."
- *What this proof does not establish:* "That the statement rejects wrong versions nobody listed and the engine did not make; the mutants were decided on a list of inputs. Nothing about hours, or about the deployed code's arithmetic."

**A weak answer:** "I proved `spec toMinSec` and the check passed, so `toMinSec` is correct." It names no wrong version that the statement rejects, and treats a pass on the course's mutants as proof that no wrong version gets through. The third prompt is the whole point of this lesson: mutation covers the wrong versions someone listed.

For 12-04-ex2m, a good answer names which locked theorem rejects each tempting wrong definition (`holds_zero` rejects `0 < k`, `kills_reversed` and `kills_zero_five` the swapped arguments, `holds_family` a list of cases), and says the theorems test the definition on these cases and families only.

## 12-05 · The trust ladder

<!-- Owner: the 12-05 lesson builder. Write every heading below; keep this order. -->

### 12-05-ex1 hint 1
Two things to do and one to watch. Prove that `zeroSort` keeps the length of its input. Before and after, read what `./prove axioms` says about each theorem; then see what the statement lock does with a change that does not change the meaning.

### 12-05-ex1 hint 2
The rung is the axiom list: a `sorry` in a helper reaches every theorem that uses it, with no warning of its own, and `./prove axioms` names it at each one. The proof itself is a definition to unfold and a library fact about the length of `List.replicate`, which `simp` knows.

### 12-05-ex1 hint 3
The proof is `unfold zeroSort`, then `simp`. In step 1, the axiom lines of both `zeroSort_length` and `zeroSort_append_length` mention `sorryAx`. In step 3, the statement-lock line names `zeroSort_length` and compares the statement you wrote with the agreed one.

### 12-05-ex1 hint 4
The full solution is `solutions/chapters/12-honest-statements/exercises/05-ex1-climb-the-ladder/ZeroSortLength.lean`.

### 12-05-ex2 hint 1
Two facts about `discount price = price - price / 10`: it is never above the price, and adding the discount back gives the price. Prove both from the definition, and see what happens to a proof that uses the declared axiom.

### 12-05-ex2 hint 2
The rung is the axiom check: `exact sub_le_self' _ _` builds with no error and no warning, and the check refuses it, because the proof rests on a principle nobody proved. A proof from the definition needs `discount` replaced by its body; after that, the goal is arithmetic with truncated subtraction and division by a numeral, which `omega` handles.

### 12-05-ex2 hint 3
Both proofs are `unfold discount`, then `omega`. The line to read in step 2 names the axiom `Discount.sub_le_self'` and the theorem that rests on it.

### 12-05-ex2 hint 4
The full solution is `solutions/chapters/12-honest-statements/exercises/05-ex2-replace-the-axiom/Discount.lean`.

### 12-05-ex2m hint 1
Prove that a number divisible by 2 and by 3 is divisible by 6, and that every multiple of 12 is a multiple of 6, without the declared lemma.

### 12-05-ex2m hint 2
The rung is the axiom check: a proof through `dvd_six_of_two_three'` builds with no warning and fails, and so does every theorem that uses it, the witness included. `omega` understands `d ∣ e` when `d` is a numeral: it turns each divisibility into a fact about a remainder.

### 12-05-ex2m hint 3
Each proof is `omega`. In `six_of_two_three`, `omega` uses `h2` and `h3` from the context without being told. For `twelve`, `omega` closes it directly. A second route also passes: `exact six_of_two_three (12 * k) (by omega) (by omega)` applies your proof of `six_of_two_three`, and each `by omega` proves one of its hypotheses.

### 12-05-ex2m hint 4
The full solution is `solutions/chapters/12-honest-statements/exercises/05-ex2m-a-lemma-nobody-proved/SixDivides.lean`.

### 12-05-st hint 1
Find the step of `insertionSort_length` at which the helper `orderedInsert_length` is used, and decide whether Lean warns there.

### 12-05-st hint 2
A rewrite uses an equation: the step that brings in the helper is the one after which `orderedInsert` has disappeared from the goal. Warnings appear only at a declaration whose own text contains `sorry`.

### 12-05-st hint 3
Compare the goal after `r3` with the goal after `r4`: one mentions `orderedInsert x (insertionSort xs)`, the other `(insertionSort xs).length + 1`. Then look at the line numbers of the build's warnings.

### 12-05-st hint 4
The protected answers are in `solutions/chapters/12-honest-statements/exercises/05-st-where-the-helper-enters/ANSWERS.toml`, with the reasoning in `EXPLAIN.md` beside it.

### 12-05 check your explanation
**A good answer, for 12-05-ex2 (replace the axiom):**

- *What I proved, and why the statement says what I meant:* "`discount price` is never above `price`, and `discount price + price / 10 = price`: the shop never charges more than the list price, and the discount it takes is exactly `price / 10`, rounded down. Both are proved from the definition, and the check lists only standard axioms, so neither rests on the teammate's `sub_le_self'`."
- *Which hypothesis or definition, if changed, breaks it:* "Proving `discount_le` with `exact sub_le_self' _ _` builds with no warning and fails the axiom rung. Changing `discount` to `price - price` keeps `discount_le` true and breaks `discount_add` at 10."
- *What this proof does not establish:* "That 10 % is the right discount, anything about prices with cents, or that the till's compiled code computes `discount` this way. It trusts the kernel and the standard axioms."

**A good answer, for 12-05-ex2m (a lemma nobody proved):**

- *What I proved:* "A number divisible by 2 and by 3 is divisible by 6, and every multiple of 12 is one of 6, with no declared axiom; the witness at `n = 6` shows both hypotheses can hold."
- *What breaks it:* "Dropping `h3` makes it false at `n = 2`. Using the declared lemma makes `six_of_two_three` and its witness fail the axiom check, with no warning from Lean; `twelve`, proved by `omega` on its own, does not use the lemma and is not affected."
- *What it does not establish:* "The general rule for coprime divisors. The same shape with 4 and 6 is false: 12 is divisible by both and not by 24."

**A weak answer:** "The build is green and there are no warnings, so the proof is verified."

**Why it is weak:** a declared axiom builds green with no warning, and a `sorry` in a helper warns only at the helper. The answer names no rung above the build: not the axiom list, not the statement lock. It also names no statement, so "verified" has nothing to refer to.

## 12-06 · Audit someone else's proof, then choose your branch

<!-- Owner: the 12-06 lesson builder. Write every heading below; keep this order. -->

### 12-06-ex1 hint 1
For each of the two pull requests, decide whether you would merge it, and name the one command whose output is your reason.

### 12-06-ex1 hint 2
Start with the build, then go down the audit questions. For question 2, try a wrong answer by hand on a scratch copy: a sort that returns `[]`, a deposit of `0` or of `bal`. A "no" found by hand goes in your notes; keep going, because a later question may have a command that shows a "no" too. The first pull request's description says its main theorem has no warning. A warning on another line, and an axiom list, can still tell you what that theorem rests on (question 5, axioms).

### 12-06-ex1 hint 3
Run `./prove axioms` on `audit/pr1/InsertSorted.lean` and read the line for `insertionSort_sorted`. For `audit/pr2/Deposit.lean`, with the body of `deposit` replaced by `0`, try `bal = 1`, `amt = 1`: what does each half say? Then run `./prove check` and `./prove axioms` on the real file. Write the command you ran, with the file's path, as `evidence`.

### 12-06-ex1 hint 4
The verdicts and the accepted commands are in `solutions/chapters/12-honest-statements/exercises/06-ex1-two-pull-requests/VERDICTS.toml`, with the reasons in `EXPLAIN.md` in the same folder.

### 12-06-ex2 hint 1
Three pull requests, three decisions. For each, the evidence is the command whose output shows why, and for two of them only one of the two commands shows it.

### 12-06-ex2 hint 2
Read every line `./prove check` prints, not only the last one: an error, and a warning naming a hypothesis, are both findings. An axiom list describes a file that built; when a proof fails, it shows `sorryAx` and not the cause. A warning that a hypothesis is unused is a clue, not a verdict: it sends you to look for a witness (question 3), and only a failed witness makes question 3 a "no". If a wrong answer survives at question 2, check question 3 before you decide: clashing hypotheses explain the survivor. Report such a pull request under question 3, with `./prove check` as the evidence line, because its output carries the warning that points at the clash; the failed witness is your reasoning, for your notes.

### 12-06-ex2 hint 3
In `audit/pr1`, read the name in the error. In `audit/pr2`, make `insertionSort` return `[]` on a scratch copy and rerun the proof; then look at `hShort` and `hFull` together and try to pick a batch size and a list that meet both. In `audit/pr3`, try a `tryWithdraw` that always returns `none`: which half rejects it?

### 12-06-ex2 hint 4
The verdicts and the accepted commands are in `solutions/chapters/12-honest-statements/exercises/06-ex2-sort-and-wallet-prs/VERDICTS.toml`, with the reasons in `EXPLAIN.md` in the same folder.

### 12-06-ex2m hint 1
Three divisibility facts, three decisions. Each one is true, and none has a function to mutate, so question 2 is part of question 1. The question is whether each proof is one you can accept, and what the statement says at the junk input.

### 12-06-ex2m hint 2
Two questions decide this item: question 5 (axioms: only the standard ones?) and question 4 (junk: is every junk input guarded or harmless?). For question 4, apply the paper-reading rule of 12-03 at a divisor of 0. A true fact declared with `axiom` is still unproved.

### 12-06-ex2m hint 3
Run `./prove axioms` on each file and look for names outside `propext`, `Quot.sound` and `Classical.choice`. For `audit/pr2`, put `b = 0` into `a / b * b + a % b = a`, with the values of `a / 0` and `a % 0` from the junk-value table of 12-03: what does the statement claim there? Paper says nothing at `b = 0`. Is the statement false, misleading or harmless?

### 12-06-ex2m hint 4
The verdicts and the accepted commands are in `solutions/chapters/12-honest-statements/exercises/06-ex2m-divisibility-prs/VERDICTS.toml`, with the reasons in `EXPLAIN.md` in the same folder.

### 12-06-st hint 1
Two questions: does the assistant's one line match the proof state Lean shows after `constructor`, and if not, which goal is missing from it?

### 12-06-st hint 2
`constructor` on a goal of the form `P ∧ Q` makes one goal for each side. Count the goals Lean lists after that line, and read the case name above each.

### 12-06-st hint 3
Run `./prove goals chapters/12-honest-statements/demos/PaysAndConserves.lean` and find the step at `constructor`. The summary names the goal tagged `left`. Answer `accurate` with `yes` or `no`, and `left_out` with the other case name.

### 12-06-st hint 4
The answers are in `solutions/chapters/12-honest-statements/exercises/06-st-the-summary-and-the-state/ANSWERS.toml`, and the reasons in `EXPLAIN.md` in the same folder.

### 12-06 check your explanation
**What I proved, and why the statement says what I meant.** Good (`12-06-ex2`): "I accepted the overdraft PR: `tryWithdraw_spec` says a request larger than the balance gets `none` and a covered request gets `some (bal - amt)`, both halves of the ticket. For question 2 I tried two wrong answers on a scratch copy: a `tryWithdraw` that always refuses fails the paying half at `bal = 20`, `amt = 5`, and one that always pays fails the refusing half at `bal = 5`, `amt = 20`. `bal - amt` appears only under `amt ≤ bal`, and `./prove axioms` lists only standard axioms. I rejected the batch PR: a sort that returns `[]` survived question 2, so I checked question 3, and `hShort` and `hFull` cannot both hold. Its evidence line is `./prove check`, whose warning names `hOut`." Weak: "I ran the commands and two PRs failed."

**Which hypothesis or definition, if changed, breaks it.** Good (`12-06-ex2m`): "If `div_mul_add_mod` dropped its `+ a % b`, the statement would be false at `a = 7`, `b = 2`. If `seven_dvd_fourteen` were proved by `decide` instead of the declared axiom, I would accept it." Weak: "Removing the axiom breaks it."

**What this proof does not establish.** Good: "My audit covered the six questions for each PR. It did not show that the accepted statements are the right requirements for the wallet or the divisibility table, that the wrong answers I tried are the only ones, or that the compiled code behaves like the Lean definitions. My verdicts trust the kernel and `./prove`." Weak: "The accepted PRs are correct."

The weak answers report a result without its evidence. An audit's value is the command anyone can rerun and the questions it did and did not ask; "correct" claims more than six questions can give.

## Review, AI items, mixed item and gate

<!-- Owner: the gate builder (review, AI items, gate, twin); 12-mx belongs to the 12-03 builder. -->

### 12-review hint 1
The teammate's `spec` must describe the 5 % fee completely: a function that meets it should be the fee, not something that only stays under 5 %. Find a wrong fee it accepts, then add what is missing.

### 12-review hint 2
This is a statement-strength check (lesson 12-01): a statement is judged by the wrong answers it rejects. `./prove check 12-review` names the wrong versions the statement still accepts. Ask of each: does it break the clause the teammate wrote, or a requirement nobody wrote down? The teammate wrote the shape half of the spec (whatever is returned is allowed); the content half (it returns what it should) is missing.

### 12-review hint 3
Try the function that charges nothing, `fun _ => 0`: `20 * 0 ≤ a` holds for every `a`. The missing half is a lower bound: one more cent of fee would be more than 5 %, so `a < 20 * f a + 20`. Join it to the teammate's clause with `∧`; the teammate's three-line proof still closes it.

### 12-review hint 4
The fixed file is `solutions/chapters/12-honest-statements/review/FeeSpec.lean`, and a model review comment is `solutions/chapters/12-honest-statements/review/REVIEW-ANSWER.md`.

### 12-ai1 hint 1
The assistant claims its sort is proved correct. Decide whether the theorem it proved says what you asked for: a sorted list holding the input's values, each as often as in the input. Then prove three facts about one input that settle it.

### 12-ai1 hint 2
Read `sortScores_correct` as a sentence and compare it, clause by clause, with `SortsTo` from 12-01. The kind of check is a kill: one input where a wrong output passes the statement. A statement that only says "the same values" cannot tell `[1, 2]` from `[1, 2, 2]`.

### 12-ai1 hint 3
Use the input `[2, 1, 2]`, which has a repeated value. `drops_repeat` is `decide`. `claim_holds_on_sample` starts `unfold Sorted`, then `decide`. `not_sortsTo` starts `unfold SortsTo Sorted`, then `decide`: `decide` cannot look inside a definition it has not been shown.

### 12-ai1 hint 4
The full solution is `solutions/chapters/12-honest-statements/ai/1-weak-spec/SortScores.lean`, and the verdict with its evidence is `solutions/chapters/12-honest-statements/ai/1-weak-spec/ANSWER.md`.

### 12-ai2 hint 1
The assistant claims `evenUp` meets `spec`, and that `spec` allows only one function. Decide whether both parts are true, and collect the evidence before you change anything.

### 12-ai2 hint 2
Two checks from this chapter settle it: the strength of the statement (does it reject wrong versions of `evenUp`?) and the axiom list of the proof. `./prove mutate` runs the first on the file's `inputs`; `./prove axioms` runs the second. Read the statement as a sentence too: how many even numbers lie between `n` and `n + 1`?

### 12-ai2 hint 3
Run `./prove mutate chapters/12-honest-statements/ai/2-correct-spec/EvenUp.lean --spec spec --impl evenUp` and `./prove axioms chapters/12-honest-statements/ai/2-correct-spec/EvenUp.lean`. If every mutant is killed and the axioms are standard, delete the two `-- GAP` markers, leave the assistant's text as it is, and run `./prove check 12-ai2`.

### 12-ai2 hint 4
The verdict with its evidence is `solutions/chapters/12-honest-statements/ai/2-correct-spec/ANSWER.md`; the file with the markers deleted is `solutions/chapters/12-honest-statements/ai/2-correct-spec/EvenUp.lean`.

### 12-ai3 hint 1
The pull request claims that every deposit leaves the vault valid, so the cap check can go. Find what the proof rests on, show that it is false, and prove the honest promise for a deposit that keeps the check.

### 12-ai3 hint 2
This is the axioms rung of the trust ladder (12-05): a green build says nothing about a declared `axiom`, and `./prove axioms` lists every axiom each theorem depends on. To show an axiom's statement false, assume it and use it at numbers where it fails. To prove the guarded deposit valid, split on the condition of its `if` with `by_cases`, as for the guarded withdrawal of 12-03.

### 12-ai3 hint 3
`miracle_is_false`: `intro h`, then `have h1 := h 1 0 0`, and `omega` sees that `1 + 0 ≤ 0` is impossible. `depositChecked_valid`: `unfold depositChecked at hStep`, then `by_cases h : v.balance + amt ≤ v.cap`; in each case `simp [h] at hStep` first.

### 12-ai3 hint 4
The full solution is `solutions/chapters/12-honest-statements/ai/3-axiom-pr/VaultDeposit.lean`, and a model review is `solutions/chapters/12-honest-statements/ai/3-axiom-pr/ANSWER.md`.

### 12-mx hint 1
Inserting one value into a list makes it exactly one element longer, for every list; and sorting by repeated insertion keeps the length.

### 12-mx hint 2
Both statements are about every list, and the functions are defined by recursion on the list, so the proof follows the same shape: one case for the empty list and one for a list with a first element `y` and a tail. In the second case, the definition of `orderedInsert` has an `if`; split on its condition with `by_cases`, and let `simp` unfold the definition. When the value goes into the tail, the induction hypothesis gives the tail's length.

### 12-mx hint 3
Start `induction ys with`, then `| nil => rfl` and `| cons y ys ih =>`, then `by_cases h : x ≤ y`. The two cases close with `simp [orderedInsert, h]` and `simp [orderedInsert, h, ih]`. For the second theorem, the step is `simp [insertionSort, orderedInsert_length, ih]`.

### 12-mx hint 4
The full solution is `solutions/chapters/12-honest-statements/exercises/mx-insert-keeps-length/InsertLength.lean`.

### 12-gate hint 1
Part A: write, for every row count `n`, that the pages hold all `n` rows and that the last page is not empty, then prove it for `pagesNeeded`. Part B: one verdict and one evidence command per pull request. Then prove pull request 1's statement, `overdraft_detected`, without its axiom.

### 12-gate hint 2
Part A is a statement-strength check: "enough pages" alone lets through every function that gives too many pages. Write each requirement as an inequality about `10 * f n`, the number of rows the pages can hold. Part B is the audit checklist of 12-06: for each pull request, ask which row of the checklist fails, and which command shows it (statement, strength, hypotheses, junk, axioms, banned constructs).

### 12-gate hint 3
Part A: "enough pages" is `n ≤ 10 * f n`; "no page left empty" says the pages hold fewer than ten rows more than needed. The proof starts `intro n`, then `unfold pagesNeeded`. Part B: run `./prove check` and `./prove axioms` on each pull request's file and read the whole output, warnings included. The fix starts `unfold tryWithdraw at h1 h2`, then one `by_cases` per withdrawal: in each case, `simp` with the case hypothesis either closes the goal (a branch that contradicts `h1` or `h2`) or leaves the arithmetic for `omega`.

### 12-gate hint 4
The reference is `solutions/chapters/12-honest-statements/gate/PageCount.lean`, and the protected verdicts are `solutions/chapters/12-honest-statements/gate/VERDICTS.toml`. Reading them before you pass marks the gate "passed with help".

### 12-gate paper rubric
**1. The proof.** A full answer writes `n + 9 = 10 · p + r` with `0 ≤ r < 10` (division with remainder; `p` is the quotient). Then `10 · p = n + 9 − r`. Since `r ≤ 9`, `10 · p ≥ n`: every row has a place, so no row is lost. Since `r ≥ 0`, `10 · p ≤ n + 9 < n + 10`: the pages hold fewer than ten rows more than `n`, so the last page has at least one row, and no page is empty. Full marks need the remainder equation, both bounds on `r` used in the right direction, and the reading of each inequality. A weak answer checks a few values of `n` (that is a test, not a proof), or says "rounding up" without deriving either inequality.

**2. The weaker statement.** (1) Any function that gives too many pages: `n / 10 + 1` (an empty page whenever `n` is a multiple of 10, including a page for 0 rows), `n` (one row per page), or the constant 1000. A reader sees empty pages at the end of the results. (2) `f n = n` satisfies the full statement at `n = 0` (`0 ≤ 0` and `0 < 10`) and at `n = 1` (`1 ≤ 10` and `10 < 11`). It fails first at `n = 2`: `2 ≤ 20` holds, but `20 < 12` does not. A good answer notices that a wrong function can pass on small inputs, which is why the hidden inputs include several page boundaries.

**3. The vacuous pull request.** The warning names `hEntries`, the only hypothesis about the entries. That warning is a clue, not the verdict: it sends you to try a witness. `omega` closed the goal from a clash among the other three: a whole number of minutes is a multiple of 60 (`ttl % 60 = 0`), the multiples of 60 near the range are 60 and 120, and neither lies between 90 and 110. No time to live satisfies all three rules, so no configuration exists, and the conclusion `entries ≤ 30` was never about a real shard. One change makes the rules satisfiable. Lowering the minimum to 60 gives the witness `ttl = 60`, and the bound of 30 still holds, since a shard then holds at most 60 / 2 = 30 entries. Raising the maximum to 120 gives the witness `ttl = 120`, and the bound fails: 60 entries fit. Either answer is full marks with its witness and its effect on the bound. A weak answer calls the theorem false: it is true, for no configuration at all (12-02).

### 12-gate-twin hint 1
Part A: write, for every `n`, that the result is a multiple of 7, at least `n`, and less than a week above `n`, then prove it for `roundUpTo7`. Part B: one verdict and one evidence command per pull request. Then prove pull request 1's statement with no `sorry` behind it.

### 12-gate-twin hint 2
Part A is a statement-strength check: "a multiple of 7, at least `n`" alone lets through every function that rounds up too far. Part B is the audit checklist of 12-06: for each pull request, ask which row fails and which command shows it. A `sorry` in a helper reaches every theorem that uses it with no warning of its own (12-05).

### 12-gate-twin hint 3
Part A: three clauses joined by `∧`: `n ≤ f n`, `f n < n + 7` and `7 ∣ f n`. The proof starts `intro n`, then `unfold roundUpTo7`. Part B: run `./prove check` and `./prove axioms` on each pull request's file. The fix: `omega` handles remainders by a number.

### 12-gate-twin hint 4
The reference is `solutions/chapters/12-honest-statements/gate/twin/RoundUpSeven.lean`, and the protected verdicts are `solutions/chapters/12-honest-statements/gate/twin/VERDICTS.toml`. Reading them before you pass marks the twin "passed with help".

### 12-gate-twin paper rubric
**1. The proof.** A full answer writes `n + 6 = 7 · w + q` with `0 ≤ q < 7`, so `r = 7 · w = n + 6 − q`. Since `q ≤ 6`, `r ≥ n`. Since `q ≥ 0`, `r ≤ n + 6 < n + 7`. And `r = 7 · w` is a multiple of 7 by its form. Uniqueness: the multiples of 7 are 7 apart, so the interval from `n` up to (not including) `n + 7` holds exactly one of them. A weak answer checks values, or proves the bounds without the remainder equation.

**2. The weaker statement.** The two functions differ first at `n = 0`: `roundUpTo7 0 = 0`, while `0 / 7 * 7 + 7 = 7`. They differ again at every multiple of 7. The clause `f n < n + 7` rejects it at 0: `7 < 7` is false. A good answer names the clause and the input together, which is exactly what a kill is (12-01).

**3. The helper nobody proved.** Lean prints its `sorry` warning on the declaration where the `sorry` is written, in `add_mod_seven`; `multiple_add` contains no `sorry` of its own, so it gets no warning. `./prove axioms` lists `sorryAx` for `multiple_add` too, because its proof uses the helper and the axiom list is the closure over everything a proof uses. The verdict is about what the theorem depends on, not about which line has a warning, so the list decides it: reject (12-05). A weak answer says the main theorem is fine and only the helper needs work.
