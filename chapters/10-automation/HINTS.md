<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 10 · Automation, honestly

Four hints for every exercise, the Mixed item, the review, the AI item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the goal's shape and the tool whose territory fits it: the map of territories is figure I26 in 10-02, and the table at the top of `CONCEPTS.md`.
- **Hint 3** gives the first line, or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

## 10-01 · `simp` is `rw` in a loop with a stopping rule

### 10-01-ex1 hint 1
`totalWait_pair`: a schedule of two delays, `a` then `b`, waits `a + b` in all. `totalWait_zero_cons`: a schedule that starts with a delay of 0 waits as long as the rest of the schedule. Each GAP is one `simp only` call.

### 10-01-ex1 hint 2
Both goals are equations about your own definition, so `simp` needs it in the brackets (lesson 10-01: an unlisted definition is a name `simp` cannot see inside). Put `simp? [totalWait]` in the GAP and read the `simp only` call it prints in the Infoview. Paste it; then remove lemmas one at a time while the goal still closes. Lean's "This simp argument is unused" warning names one for you.

### 10-01-ex1 hint 3
After unfolding, the first goal is `a + (b + 0) = a + b` and the second is `0 + totalWait ds = totalWait ds`. Each needs one arithmetic lemma from lesson 07-02 besides `totalWait`: the one for `n + 0` and the one for `0 + n`.

### 10-01-ex1 hint 4
The full solution is `solutions/chapters/10-automation/exercises/01-ex1-shrink-a-simp/ShrinkSimp.lean`.

### 10-01-ex2 hint 1
`tries_append`: joining two retry schedules adds their numbers of tries. `tries_snoc`: a schedule with one more delay at the end has one more try.

### 10-01-ex2 hint 2
`tries_append` has the shape of `totalWait_append`: an equation about a function on a joined list, proved by induction on the first list (chapter 08), with `simp` doing the unfolding in each case. Copy that proof and change what `simp` must unfold. `tries_snoc` is one `simp` call: the tagged `tries_append` splits the join, and the brackets must let `simp` see inside `tries` for `tries [e]`.

### 10-01-ex2 hint 3
The first line of `tries_append` is `induction xs with`, then `| nil => simp [tries]`. `tries_snoc` is `simp [tries]`.

### 10-01-ex2 hint 4
The full solution is `solutions/chapters/10-automation/exercises/01-ex2-teach-simp-a-lemma/RetryTries.lean`.

### 10-01-ex2m hint 1
`parity_two_mul_add_one`: every odd number `2 * k + 1` has parity 1. `parity_odd_add_even`: the parity of an odd number plus the parity of an even number is 1.

### 10-01-ex2m hint 2
The first is a statement about every `k`, proved by induction on `k` (chapter 08), like `parity_two_mul` beside it. The tagged lemmas do the arithmetic in the step: `two_mul_succ` writes `2 * (k + 1)` as `2 * k + 2`, and `parity_add_two` steps down by 2. What is left is the induction hypothesis. The second is one `simp`: both parity lemmas are tagged.

### 10-01-ex2m hint 3
The proof of `parity_two_mul` works here line for line: `induction k with`, then `| zero => simp [parity]`, then `| succ k ih => simp [ih]`. `parity_odd_add_even` is `simp`.

### 10-01-ex2m hint 4
The full solution is `solutions/chapters/10-automation/exercises/01-ex2m-parity-by-simp/ParityStep.lean`.

### 10-01-st hint 1
Each question asks you to read a goal that Lean printed, not to write a proof: what is left after `simp only`, and where `simp` stopped.

### 10-01-st hint 2
`simp only [..]` rewrites with exactly its list (figure I1000 in 10-01). In the residue, find the piece no lemma in the list mentions, and name the lemma whose left side is that piece. For the last question, a normal form is the goal at the step where `simp` stopped and another tactic had to finish.

### 10-01-st hint 3
The first residue starts with `[].length`; the fold of library lemmas in 10-01 shows which list lemma has that left side. The second residue starts with `0 +`: lesson 07-02 has a lemma for `0 + n`, and it is not the one for `n + 0`. In `RetryLog.double_add`, the `simp` line carries the anchor; `omega` comes after it.

### 10-01-st hint 4
The answers are in `solutions/chapters/10-automation/exercises/01-st-the-missing-lemma/ANSWERS.toml`, and the reasoning in `EXPLAIN.md` in the same folder.

### 10-01 check your explanation
**A good answer, for 10-01-ex2 (tries of a retry schedule):**

- *What I proved, and why the statement says what I meant:* "Joining two retry schedules adds their numbers of tries, and one more delay means one more try. `tries` counts the entries of the list, so the statements are about counts, as I meant."
- *Which hypothesis or definition, if changed, breaks it:* "If `tries` counted only nonzero delays, `tries_snoc` would fail for `e = 0`. If `tries_append` were not tagged `@[simp]`, the single `simp [tries]` in `tries_snoc` could not split `log ++ [e]` and would leave a goal; `tries_append` is the lemma that does the work."
- *What this proof does not establish:* "That a real client retries as the list says, or that it stops: the theorems are about a list of numbers."

**A good answer, for 10-01-ex2m (parity of odd numbers):**

- *What I proved:* "Every odd number `2 * k + 1` has parity 1, and an odd number's parity plus an even number's parity is 1."
- *What breaks it:* "Without the tagged `two_mul_succ`, `simp` cannot see `2 * (k + 1) + 1` as a number plus 2, so `parity_add_two` never fires and the step stays open. `parity_two_mul_add_one` and `parity_two_mul` do the work in the last theorem."
- *What it does not establish:* "That `parity n` equals `n % 2`: `parity` is a definition of this file, and no theorem here connects it to `%`."

**A weak answer:** "simp proved it."

**Why it is weak:** it names the tactic, not the lemmas. A reader cannot tell which fact makes the claim true, and cannot check whether the proof would survive a change to the simp set.

## 10-02 · Deciders: `decide`, `Decidable`, `omega`

### 10-02 lab notes
For the Tactic Predictor (`examples/Territory.lean`): `seven_dvd`, `retry_429`, `not_prime_57` (after `unfold Prime`) and `sub_add_one_at_zero` have no free variables, so `decide` can evaluate them. `mod_three_of_mod_six`, `solve_linear`, `sub_add_one_of_pos` and `mod_two_cases` are linear arithmetic with a variable, `omega`'s territory. `log_length` is about list lengths, which library simp lemmas rewrite. `apply_eq` is about an unknown function, which neither `decide` nor `omega` can see into; lesson 10-03 is about it.

### 10-02-ex1 hint 1
Four claims, one tactic each. Two of them have no variables at all: 9 divides 117, and the retry policy does not retry a 404. The other two are about every `n`, or every `x` and `y`, that satisfy a hypothesis.

### 10-02-ex1 hint 2
Sort by territory (I26). A closed question, with no variables left, is `decide`'s: it evaluates the question through a `Decidable` instance. Linear arithmetic with variables, including remainders by a fixed number and multiples like `2 * x`, is `omega`'s. If `decide` says "Expected type must not contain free variables", the claim has a variable and belongs to the other tool.

### 10-02-ex1 hint 3
`nine_dvd` and `no_retry_404`: `decide` (for `nine_dvd`, `omega` works too, because divisibility of fixed numbers is inside both territories). `mod_five_of_mod_ten` and `double_lt`: `omega`.

### 10-02-ex1 hint 4
The full solution is `solutions/chapters/10-automation/exercises/02-ex1-decide-or-omega/DecideOrOmega.lean`.

### 10-02-ex2 hint 1
`codes_below_600`: every status on the retry list has a code below 600. `code_below_600`: the same fact for one status `s`, where `h` says that `s` is on the list.

### 10-02-ex2 hint 2
The first statement is closed: its `∀` ranges over a fixed list of five statuses, so `decide` can check every entry, as it did for `shouldRetry_503`. The second has a free variable `s`, and `decide` refuses it. Two ways out: put `s` back into the goal, so that the statement is again about every element of the list (`revert`, lesson 08-04, moves a variable and the hypotheses about it back into the goal); or use the first theorem, which already says it for every element, by applying it to `s` and `h`.

### 10-02-ex2 hint 3
`codes_below_600` is `decide`. `code_below_600` is `revert s` followed by `decide`, or the single line `exact codes_below_600 s h`.

### 10-02-ex2 hint 4
The full solution is `solutions/chapters/10-automation/exercises/02-ex2-the-retry-list/RetryCodes.lean`.

### 10-02-ex2m hint 1
`not_prime_187`: 187 is not prime, so it has a divisor `m` with `2 ≤ m < 187`. `prime_101`: 101 is prime, so no such divisor exists. `cast_sub_of_le`: if `b ≤ a`, subtracting before or after the cast to `Int` gives the same number. `cast_sub_needs_le`: if `b > a`, `Nat` subtraction stops at 0 and `Int` subtraction does not.

### 10-02-ex2m hint 2
Copy the proof of `not_prime_91` into the first GAP and read the error: "maximum recursion depth has been reached". That is the third outcome of a decider, a limit, not a "no". So supply the idea yourself: name a divisor. `¬ Prime 187` means `Prime 187 → False`, so the proof starts with `intro h`. Then `h.2`, the second half of `Prime 187`, says no `m` in range divides 187; apply it to your divisor and three closed checks, and it gives `False`. For `prime_101` there is no divisor to name: every check must pass, so let `decide` evaluate them after unfolding `Prime`. `cast_sub_of_le` has variables, so `decide` refuses it; it is linear arithmetic with casts, which `omega` reads. In `cast_sub_needs_le`, `omega` on the bare goal reports no usable constraints: it does not choose values for a `∀`. Choose them yourself with `have`.

### 10-02-ex2m hint 3
187 = 11 · 17. The first GAP is `intro h`, then `exact h.2 11` followed by three `(by decide)`, one for each of `11 < 187`, `2 ≤ 11` and `11 ∣ 187`. The second GAP is `unfold Prime`, then `decide`. The third is `omega`. The fourth is `intro hAll`, then `have h01 := hAll 0 1`, then `omega`: at `a = 0`, `b = 1` the left side is the cast of `0 - 1 = 0` and the right side is `-1`.

### 10-02-ex2m hint 4
The full solution is `solutions/chapters/10-automation/exercises/02-ex2m-is-187-prime/PrimeOrNot.lean`.

### 10-02-st hint 1
The report has two parts. The constraint lines say what `omega` could read, written with letters. The `where` lines say which term each letter stands for.

### 10-02-st hint 2
`↑` is read "cast": `omega` moves facts about natural numbers into `Int`. Find `x * x` in the `where` lines to answer the first question. The hypothesis `x ≤ y` says that `y` minus `x` is not negative. The opposite of the goal `x * x ≤ y * y` says that `x * x` is larger than `y * y`, by at least 1 for whole numbers.

### 10-02-st hint 3
The atom for `x * x` is `c`. The hypothesis line uses `a` and `b`; the opposite-of-the-goal line uses `c` and `d`. Before you choose a reason, test the claim with `x = 1` and `y = 2`: is it false there, or anywhere with `x ≤ y`?

### 10-02-st hint 4
The answers are in `solutions/chapters/10-automation/exercises/02-st-the-two-squares/ANSWERS.toml`. Write yours before you open it.

### 10-02 check your explanation
**A good answer, for 10-02-ex2 (the retry list):**

- *What I proved, and why the statement says what I meant:* "Every status on the retry list has a code below 600, both as a statement about the whole list and for any one status `s` known to be on it. The list is the one `shouldRetry` reads, so the fact is about the statuses the client actually retries."
- *Which hypothesis or definition, if changed, breaks it:* "Without `h : s ∈ retryable`, `code_below_600` is false: a status with code 700 is a counterexample. Adding such a status to `retryable` breaks both theorems, and `decide` would then say the closed one is false."
- *What this proof does not establish:* "That 600 is the right bound, or that these are the statuses worth retrying; that is the policy's choice. It also says nothing about the HTTP client that calls `shouldRetry`."

**A good answer, for 10-02-ex2m (is 187 prime?):**

- *What I proved:* "187 is not prime, by the divisor 11, and 101 is prime, by checking every candidate below it."
- *What breaks it:* "Naming a number that does not divide 187, such as 3, breaks the first proof: the third `decide` reports that `3 ∣ 187` is false."
- *What it does not establish:* "Anything about other numbers, or that the course's `Prime` agrees with the textbook definition; that agreement is my reading. `decide` stopping on 187 was a limit, not evidence either way."

**A weak answer:** "`decide` proves things about numbers and `omega` proves the rest, so I used whichever worked."

**Why it is weak:** it names no territory and no reason a tool stopped. It does not say which theorem was proved, which hypothesis matters, or that a limit is not a "no".

## 10-03 · `grind`

### 10-03-ex1 hint 1
The clamp returns one of three values, `minMs`, `maxMs` or `rawMs`, depending on two comparisons. The goal says the result is never below `minMs`, and you may assume `minMs ≤ maxMs`.

### 10-03-ex1 hint 2
`grind` uses a definition only when it is told to. Name the definition in the call, between square brackets, and `grind` will split its `if`s and do the arithmetic in each branch.

### 10-03-ex1 hint 3
The answer is one line that starts `grind [`. The name between the brackets is the function in the statement.

### 10-03-ex1 hint 4
The full solution is `solutions/chapters/10-automation/exercises/03-ex1-tell-grind-the-definition/ClampLower.lean`.

### 10-03-ex2 hint 1
The next delay is the clamp of a new raw delay, `prevMs * 2 + 10`. The goal says that this clamped value is at least `prevMs`, provided `prevMs ≤ maxMs`.

### 10-03-ex2 hint 2
`grind` needs to see through two definitions: `nextBackoffMs`, which calls `clampBackoffMs`, and the clamp itself. If you name only one, the report's assignment gives `nextBackoffMs prevMs minMs maxMs` a value the real function cannot take there: that is the black box. The worked theorem bounds the clamp by `minMs` and `maxMs`, which says nothing about `prevMs`, so naming it does not help.

### 10-03-ex2 hint 3
Name both definitions in one call: `grind [nextBackoffMs, …]`.

### 10-03-ex2 hint 4
The full solution is `solutions/chapters/10-automation/exercises/03-ex2-the-next-delay/NextBackoff.lean`.

### 10-03-ex2m hint 1
`two_steps_anywhere`: starting from any `n`, two steps of the rule add four. `steps_closed_form`: after `k` steps from `0`, the sequence has gone up by two, `k` times.

### 10-03-ex2m hint 2
`grind` fires `hf` on every term on its board that matches one of its patterns, `f (n + 1)` or `f n`, up to numerals and up to the buckets, and each instance brings new terms that can match in turn. The first statement needs no help: the goal already holds `f (n + 2)` and `f n`, which match. The second is a claim about every `k`; prove it by induction on `k` (chapter 08), and let `grind` combine the induction hypothesis with the rule in the step.

### 10-03-ex2m hint 3
`two_steps_anywhere` is one word, `grind`. `steps_closed_form` starts `induction k`, then one `·` per goal: `simp` for the base case, `grind` for the step. The step's induction hypothesis has no name you can type (the Infoview marks it with `✝`); `grind` uses it anyway, because it reads every hypothesis.

### 10-03-ex2m hint 4
The full solution is `solutions/chapters/10-automation/exercises/03-ex2m-steps-of-a-progression/Progression.lean`.

### 10-03-st hint 1
Each report ends with a block of values, one line per unknown, written `name := value`. Write the values of the inputs down, and the value the report gives to the function call, before you answer.

### 10-03-st hint 2
To tell a black box from a real counterexample, compute the real function at the assigned inputs, by its definition, and compare it with the value the report gives to the call. If they agree, the inputs are real; if not, `grind` did not know the function. `nextBackoffMs` clamps `prevMs * 2 + 10`.

### 10-03-st hint 3
In `GrindLowerNoHyp`, `rawMs` and `minMs` are both assigned `1`, so `rawMs < minMs` is false; `maxMs` is assigned `0`. In `GrindNextBlackBox`, the call names one definition between the brackets; the goal mentions another.

### 10-03-st hint 4
The protected answers are in `solutions/chapters/10-automation/exercises/03-st-the-values-grind-found/ANSWERS.toml`, and the reasoning in `EXPLAIN.md` in the same folder.

### 10-03 check your explanation
**A good answer, for 10-03-ex2 (the next delay):**

- *What I proved, and why the statement says what I meant:* "For every previous delay that is within the maximum, `prevMs ≤ maxMs`, the next delay is at least the previous one: the schedule never gets shorter while it is still in range. It holds branch by branch of the clamp of `prevMs * 2 + 10`: below `minMs` the result is `minMs`, which is above `prevMs * 2 + 10`; above `maxMs` it is `maxMs`, which is at least `prevMs` by the hypothesis; otherwise it is `prevMs * 2 + 10` itself."
- *Which hypothesis or definition, if changed, breaks it:* "Without `h : prevMs ≤ maxMs`, a previous delay above the maximum is clamped down to `maxMs`, which is shorter. If `nextBackoffMs` used `prevMs / 2` instead of `prevMs * 2 + 10`, the statement would be false: in a range from 10 to 1000, a delay of 100 would be followed by 50."
- *What this proof does not establish:* "`grind` was told `nextBackoffMs` and `clampBackoffMs`, and nothing else; the worked bound `clampBackoffMs_in_bounds` would not have helped, since it compares the clamp with `minMs` and `maxMs`, not with `prevMs`. The proof says nothing about whether the schedule ever reaches `maxMs`, how long a retry waits, or what happens once `prevMs` is above `maxMs`."

**A good answer, for 10-03-ex2m (steps of a progression):**

- *What I proved:* "For every sequence that goes up by two at each step, two steps from anywhere add four, and `k` steps from the start add `2 * k`."
- *What breaks it:* "A different rule in `hf`, such as going up by three, makes both statements false. Dropping `hf` leaves `f` unconstrained."
- *What it does not establish:* "That any particular sequence satisfies `hf`; the witnesses show only that one does, the odd numbers. The induction is mine; `grind` did the step's arithmetic."

**A weak answer:** "`grind` proved it, so it is true."

**Why it is weak:** it names no hypothesis or definition, does not say what `grind` was given, and confuses "a tactic closed it" with an explanation of why the statement holds.

## 10-04 · `try?` and the suggestion workflow

### 10-04-ex1 hint 1
Two goals about two definitions in the file. The first says that two delays in front of a schedule add both to its total, in either order. The second says that from the fourth try on, the wait is 1000 ms. You do not have to find a proof from nothing: you start from `try?`'s list and hand in a proof you can read.

### 10-04-ex1 hint 2
Replace `sorry -- GAP` by `try?` and read the Infoview. Every call on the list closed the goal. Read each with the three questions (figure I67, the READ station): has the course taught every word in it, does it name what the proof uses, can you say why it works? The checker refuses an option or a library lemma the course has not introduced, but not the `=` modifier or a `grind =>` script; those are your test. `omega` and a bare `grind` fail on both goals: neither was told the definition (lesson 10-03).

### 10-04-ex1 hint 3
For `totalWait_two`, keep `grind only [totalWait]`, or write `simp only [totalWait]` and then `omega`. For `waitMs_late`, keep `grind only [waitMs]`; there `simp only [waitMs]` and `omega` fail, because `omega` cannot read the `if` that is left.

### 10-04-ex1 hint 4
The full solution is `solutions/chapters/10-automation/exercises/04-ex1-ask-read-keep/AskReadKeep.lean`.

### 10-04-ex2 hint 1
Show that the next delay is never below `minMs`, as long as `minMs ≤ maxMs`. The clamp's upper bound above it is already proved; you write the proof of the lower bound of the next delay, and you choose its call with care.

### 10-04-ex2 hint 2
The goal is about two of your definitions, so the tactic must be told about both (lesson 10-03): the teammate's call names only the clamp, and its report gives `nextBackoffMs prevMs minMs maxMs` a value. "Smallest" means: names the definitions the proof uses and nothing else, with no option, modifier or invented name the course has not taught.

### 10-04-ex2 hint 3
`grind only [nextBackoffMs, clampBackoffMs]`. The call with `#7034`-style names passes the check too, but no reader can check what those names refer to.

### 10-04-ex2 hint 4
The full solution is `solutions/chapters/10-automation/exercises/04-ex2-shrink-the-suggestion/ShrinkClamp.lean`.

### 10-04-ex2m hint 1
Four facts joined by "and": 7 divides 91, 5 does not divide 91, the remainder of `n` by 2 is 0 or 1, and the gcd of 0 and `a` is `a`. Prove all four with one splitting line and one closing line.

### 10-04-ex2m hint 2
`refine ⟨?_, ?_, ?_, ?_⟩` leaves one goal per fact. Then `all_goals first | …` offers the same closers to each goal. Sort the facts by territory: a closed claim is `decide`'s, linear arithmetic with a remainder by a numeral is `omega`'s, and an identity a library lemma states is `simp`'s.

### 10-04-ex2m hint 3
`all_goals first | decide | omega | simp`. If you leave out `simp`, the gcd goal fails with omega's report, because `first` shows the last alternative's failure, and `omega` sees the gcd as an atom.

### 10-04-ex2m hint 4
The full solution is `solutions/chapters/10-automation/exercises/04-ex2m-three-closers/ThreeClosers.lean`.

### 10-04-st hint 1
Three questions about one message: which tactic wrote it, which line would show the other tactic's message instead, and for which `x` the claim fails.

### 10-04-st hint 2
`first` runs its alternatives in order and keeps only the last failure. Look at what the message complains about: a variable in the goal, or a lack of usable facts? Each tactic fails in its own words (lesson 10-02).

### 10-04-st hint 3
The message is about free variables, so it is `decide`'s. Put the other tactic last to keep its failure. For the value, evaluate `x - 1 + 1` at the smallest natural number.

### 10-04-st hint 4
The protected answers are in `solutions/chapters/10-automation/exercises/04-st-the-error-first-kept/ANSWERS.toml`; `demos/FirstOmegaLast.lean` shows the reordered line and its error.

### 10-04 check your explanation
**A good answer, for 10-04-ex2 (the next delay's lower bound):**

- *What I proved, and why the statement says what I meant:* "For every previous delay, the next delay is never below `minMs`, as long as `minMs ≤ maxMs`. I kept `grind only [nextBackoffMs, clampBackoffMs]`: it names the two definitions the proof needs, says `grind` uses nothing else, and has no modifier or invented name. It holds because the next delay is the clamp of `prevMs * 2 + 10`, and each branch of the clamp is at least `minMs`: the first returns `minMs`, the second returns `maxMs`, which is at least `minMs` by `hValid`, and the third returns a raw delay that is not below `minMs`."
- *Which hypothesis or definition, if changed, breaks it:* "Without `hValid`, a large raw delay becomes `maxMs`, which can be below `minMs`. The teammate's call, which names only the clamp, fails, because `grind` then treats `nextBackoffMs` as an unknown function."
- *What this proof does not establish:* "Nothing about the upper bound of the next delay, a configuration with `minMs` above `maxMs`, or the retry loop that calls `nextBackoffMs`. The call I kept closes the goal; the explanation above is mine, not the tactic's."

**A good answer, for 10-04-ex2m (four facts):**

- *What I proved:* "Four facts at once: 7 divides 91, 5 does not, every `n` leaves remainder 0 or 1 when divided by 2, and `Nat.gcd 0 a = a`. `decide` evaluated the two closed claims, `omega` the remainder, `simp` the gcd identity."
- *What breaks it:* "Changing 91 to 95 makes the first two facts false. Dropping `simp` from the `first` line leaves the gcd goal to `omega`, which sees the gcd as an atom."
- *What it does not establish:* "Why 91 is 7 times 13: `decide` computed it. The `first` line also hides which closer closed which goal; bullets show it."

**A weak answer:** "`try?` found it, so I pasted it."

**Why it is weak:** it says which tool produced the line, not why the goal holds, and not whether the line uses anything the course has not taught or that a reader could not check.

## 10-05 · When automation hides the idea

### 10-05-ex1 hint 1
`length_append_nil_eq`: `h` counts `xs ++ []`, the log with nothing appended, and the goal counts `xs` itself. They are the same number, written in two ways. `wait_two_more_le`: a schedule whose total plus `a` is below `n` gets the delays `a` and `b` in front; its new total is at most `n + b`.

### 10-05-ex1 hint 2
The first is the shape of lesson 10-05's `demos/SimpaBothSides.lean`: the goal and `h` reach the same statement once both are simplified, and `exact h` alone is refused because their types differ until then. One tactic simplifies both and then closes the goal with `h`. The second is "normalise, then decide": unfold `totalWait` with a `simp only` that names it, which leaves arithmetic about the atom `totalWait ds`, the territory of the decider for linear arithmetic (10-02).

### 10-05-ex1 hint 3
The first GAP is one line, `simpa using h`. The second GAP is `simp only [totalWait]`, then `omega` on the next line. Put the cursor at the end of the `simp only` line and compare its residue with your prediction.

### 10-05-ex1 hint 4
The full solution is `solutions/chapters/10-automation/exercises/05-ex1-simp-then-finish/SimpThenFinish.lean`.

### 10-05-ex2 hint 1
Padding every delay by `pad` milliseconds should add `pad` once per delay to the total wait: the new total is the old total plus `pad` times the number of delays. The worked proof shows the same kind of claim for doubling.

### 10-05-ex2 hint 2
Keep the shape of the worked proof: induction on `ds`, `rfl` for the empty schedule, and in the step `simp only` with the two definitions, then `omega`. Read `omega`'s report if the copy fails: the step's goal says `pad * (d :: ds).length`, while `ih` says `pad * ds.length`, and to `omega` those are two unrelated atoms. Two library facts make them match: the length of `d :: ds` is `ds.length + 1` (`List.length_cons`, lesson 10-01), and `n * (m + k) = n * m + n * k` (`Nat.mul_add`, lesson 07-02).

### 10-05-ex2 hint 3
The step is `simp only [padDelays, totalWait, List.length_cons, Nat.mul_add]`, then `omega`.

### 10-05-ex2 hint 4
The full solution is `solutions/chapters/10-automation/exercises/05-ex2-the-padded-schedule/PaddedSchedule.lean`.

### 10-05-ex2m hint 1
Start at 3 and add 4 each time: `3 = 1 * 3`, `3 + 7 = 2 * 5`, `3 + 7 + 11 = 3 * 7`. The claim is that the first `n` numbers add up to `n * (2 * n + 1)`. The worked proof shows a closed form for the sum of the first `n` numbers in the same way.

### 10-05-ex2m hint 2
Keep the shape of the worked proof: induction on `n`, `rfl` for zero, and in the step `simp only` with the definition and the two distributive laws, then `omega`. Both the goal's right side `(k + 1) * (2 * (k + 1) + 1)` and the hypothesis `ih : sumByFour k = k * (2 * k + 1)` are products of sums, which `omega` reads as atoms. Multiply out both, or they will not share an atom.

### 10-05-ex2m hint 3
The step is `simp only [sumByFour, Nat.mul_add, Nat.add_mul] at ih ⊢`, then `omega`.

### 10-05-ex2m hint 4
The full solution is `solutions/chapters/10-automation/exercises/05-ex2m-steps-of-four/SumByFour.lean`.

### 10-05-ex3 hint 1
`insert_perm`: putting `x` into `xs` at the place `insert` chooses gives the same elements as putting `x` in front. `sort_perm`: sorting gives back the same elements as the input, each as often as before.

### 10-05-ex3 hint 2
Both are by induction on `xs`. In `insert_perm`, the empty case is `[x]` against `[x]`. In the step, `insert x (y :: ys)` asks whether `x ≤ y`: split with `by_cases`, and let `simp` unfold `insert` using the case hypothesis. If `x ≤ y`, both sides become the same list. Otherwise the goal is `y :: insert x ys ~ x :: y :: ys`: from `ih`, put `y` in front of both sides (`List.Perm.cons`), then swap the first two elements (`List.Perm.swap`), and chain the two permutations (`List.Perm.trans`). In `sort_perm`, the step's left side unfolds to `insert x (insertionSort xs)`: `insert_perm` takes it to `x :: insertionSort xs`, and `ih` with `x` in front takes that to `x :: xs`.

### 10-05-ex3 hint 3
`insert_perm`: `by_cases h : x ≤ y`, and in each branch `simp [insert, h]`; the second branch ends with `exact (ih.cons y).trans (Perm.swap x y ys)`. `sort_perm`: in the step, `simp only [insertionSort]`, then `exact (insert_perm x _).trans (ih.cons x)`.

### 10-05-ex3 hint 4
The full solution is `solutions/chapters/10-automation/exercises/05-ex3-sorting-keeps-every-element/InsertPerm.lean`.

### 10-05-st hint 1
`omega` failed in the induction step. Its report is a picture of what it saw: each `where` line names an atom, an expression it treats as one unknown number, and the lines above say which values it could not rule out.

### 10-05-st hint 2
Put the cursor at the end of the `simp only` line of `demos/SumToAtoms.lean` and compare the goal and `ih` with the `where` lines. Which product of unknowns appears in the multiplied-out goal? Which product does `ih` contain instead, and does the report mention it?

### 10-05-st hint 3
The goal contains `k * k`, the atom `b` in the report; `ih` still says `k * (k + 1)`, which the report never mentions. The fix is a location clause on the `simp only` line, naming the hypothesis as well as the goal.

### 10-05-st hint 4
The protected answers are `solutions/chapters/10-automation/exercises/05-st-the-atom-in-the-hypothesis/ANSWERS.toml`, and the model explanation is `EXPLAIN.md` in the same folder.

### 10-05 check your explanation
**A good answer, for 10-05-ex2 (the padded schedule):**

- *What I proved, and why the statement says what I meant:* "Adding `pad` milliseconds to every delay adds `pad * ds.length` to the total wait. The step holds because the new first delay `d + pad` adds `d` and one `pad`, the rest adds its old total plus `pad * ds.length` by the hypothesis, and `pad * (ds.length + 1)` is `pad * ds.length + pad`."
- *Which hypothesis or definition, if changed, breaks it:* "If `padDelays` multiplied each delay by `pad` instead of adding it, the claim would be false. Without `List.length_cons` and `Nat.mul_add`, the proof breaks too, because the goal's product and the hypothesis's product are different atoms."
- *What this proof does not establish:* "Anything about a running client, its timers or a schedule stored in another form; it is about this list model."
- *(Fourth habit) The fact each automated line used:* "`simp only`: the definitions, the length of a list with one more element, and multiplying out; `omega`: adding up linear terms."

**A good answer, for 10-05-ex2m (steps of four):**

- *What I proved:* "The first `n` numbers of 3, 7, 11, …, each 4 more than the one before, add up to `n * (2 * n + 1)`. The step holds because the sum so far is `k * (2 * k + 1)` by the hypothesis, the next number is `4 * k + 3`, and `(k + 1) * (2 * (k + 1) + 1)` is exactly their sum once both are multiplied out."
- *What breaks it:* "Defining `sumByFour` with `4 * n + 1` instead of `4 * n + 3`: the claim fails at `n = 1`. In the proof, rewriting only the goal: `ih` keeps the product `k * (2 * k + 1)`, which `omega` reads as an atom unrelated to the goal's products, so the `at ih ⊢` is needed."
- *What it does not establish:* "That any other summation, a loop or a formula elsewhere, agrees with this recursive `sumByFour`."
- *(Fourth habit) The fact each automated line used:* "`simp only`: the definition of `sumByFour`, then multiplying out in the goal and in `ih`; `omega`: adding up linear terms in the shared atoms."

**A weak answer:** "`omega` did it, so it is true."

**Why it is weak:** it reports the verdict and calls it the reason. It states no algebra for the step, no definition or lemma the proof depends on, and nothing the proof leaves out. A reader learns that the claim is true and nothing about why.

## 10-mx · Mixed

### 10-mx hint 1

If every delay in a schedule is at most 10 ms, the schedule waits at most 10 ms per delay in total. For one delay that is the rule itself; each further delay adds at most 10 ms to the sum and exactly one to the length.

### 10-mx hint 2

The goal is about every list, and `totalWait` is defined by its two cases, so the proof is an induction on `xs` (chapter 08). The hypothesis `h` is about `xs` too, so it comes along into each case: in the `cons` case it talks about `y :: ys`, and the induction hypothesis `ih` asks for a bound on every element of `ys` before it gives you anything. `simp at h` rewrites a statement about the elements of `y :: ys` into one about `y` and one about `ys` (lesson 10-01). The last step is linear arithmetic.

### 10-mx hint 3

In the `cons` case: `simp at h`, then `simp [totalWait]`, then turn `ih` into a fact with `have := ih h.2`. Read the state after each line.

### 10-mx hint 4

The full proof is in `solutions/chapters/10-automation/exercises/mx-wait-within-budget/WaitBudget.lean`, and the explanation in `EXPLAIN.md` next to it.

## 10-review · Review

### 10-review hint 1

The teammate claims that no tier gets more than 1000 requests a minute. Their proof builds on their machine. The question is what the proof rests on: run the check and `./prove axioms` and read what they print about `all_rates_le`.

### 10-review hint 2

`native_decide` runs compiled code and records the answer as an axiom of its own, so the kernel never checks the 5000 cases. The course's evidence table puts it in one line: it covers the same claim as `decide`, via compiled code, and it trusts the compiler. A check that walks the table one tier at a time is what hit the recursion limit, so the fix should not walk the table at all: prove the bound for an arbitrary tier `t`. After `unfold rateLimit` the goal is an `if` on `t < 3`, and `by_cases` (lesson 05-06) splits on exactly that condition.

### 10-review hint 3

Start with `intro t _` and `unfold rateLimit`. Then `by_cases h : t < 3`, and in each case `simp [h]` picks the branch.

### 10-review hint 4

The fixed proof is in `solutions/chapters/10-automation/review/RateTable.lean`, and a model review comment in `REVIEW-ANSWER.md` next to it.

## 10-ai1 · AI item

### 10-ai1 hint 1

The assistant's proof built against version 1 of the retry library and does not build against version 2. Find out which of the two library changes each error comes from, then repair the proof so it no longer depends on what can change quietly.

### 10-ai1 hint 2

A plain `simp` uses every lemma tagged `@[simp]` in scope; `simp [l]` adds `l`; `simp only [l]` uses exactly the listed lemmas (lesson 10-01). Version 2 removed a name the proof lists, and took the tag off a lemma the proof used without listing it. Put the cursor after the `simp` line and look at the outermost `totalWait`: which lemma rewrites `totalWait` of a list that starts with `first ::`?

### 10-ai1 hint 3

The lemmas the proof needs are `totalWait_cons` and `totalWait_concat`. List both in a `simp only`, then read what is left: arithmetic in which `totalWait ds` is one unknown number.

### 10-ai1 hint 4

The repaired proof is in `solutions/chapters/10-automation/ai/1-simp-everywhere/RetrySchedule.lean`, and the verdict with its evidence in `ANSWER.md` next to it.

## 10-ai2 · AI item

### 10-ai2 hint 1

The assistant claims three things: its `simp only` call is what `simp?` prints for the teammate's line, every name in it exists and is used, and the proof builds on standard axioms only. Check each claim with a tool before you change anything; deciding that it is wrong without evidence is the same mistake as accepting it without evidence.

### 10-ai2 hint 2

`simp?` runs `simp` and prints the `simp only` call that repeats it (lesson 10-01). Run it on the teammate's line, `simp? [elapsedMs]`, in region `g1`, and compare its list with the assistant's. A `simp only` argument that `simp` never uses is reported as unused, so a clean build is evidence too. `./prove axioms` reads the axiom list.

### 10-ai2 hint 3

The suggestion lists the same six names as the assistant, in the same order, and the build shows no warning. The axiom list holds standard axioms only, with no `sorryAx`. Both kills are proved. Put the assistant's two lines back, delete the `-- GAP` marker, and run `./prove check 10-ai2`.

### 10-ai2 hint 4

The verdict with its evidence is `solutions/chapters/10-automation/ai/2-pinned-simp/ANSWER.md`; the file with the marker deleted is `solutions/chapters/10-automation/ai/2-pinned-simp/ElapsedTime.lean`.

## 10-gate · Gate 10 and its twin

Opening hint 3 or 4 of the gate or the twin records the gate as "passed with help" on your machine. Mastery needs one pass without them, on the gate or on the twin. This is an honour system.

### 10-gate hint 1

Part A: for each goal, before you pick a tactic, say in words what kind of claim it is. Does it mention a variable? Is it arithmetic with `+`, `-`, `%` and multiplication by a number, or a fact about lists or a definition? Part B: two statements hold for every list or every number, and one says a particular number is not prime. Part C: `simp` rewrites with the lemmas in its set until none applies; ask what is left when it stops.

### 10-gate hint 2

Territories (lesson 10-02): `decide` evaluates a claim with no free variables, including a bounded `∀ c ∈ list`; `omega` is a procedure for linear arithmetic over `Nat` and `Int`, with `%` and `/` by numerals and truncated subtraction, and it treats everything else as an atom; `simp` unfolds what you give it, uses `h` when you write `simp [h]`, and knows the library's list lemmas (lesson 10-01). Part B: induction (chapter 08); in the step, make `simp` show the `if` or the products, then let `omega` finish, and remember that `omega` sees `k * (k + 1)` and `(k + 1) * (k + 2)` as two unrelated atoms until they are multiplied out (lesson 10-05). For the prime, `decide` stops at the recursion limit: name a divisor instead. Part C: a bare `simp` decides a closed comparison such as `100 < 150` and then takes the branch of the `if` (lesson 10-01, `demos/SimpDecidesIf.lean`). After `simp` unfolds `countAbove` on `150 :: xs`, which branch of `if 100 < 150 then 1 else 0` is left, and does `simp` stop there? Then: does any lemma in the default simp set reorder a sum?

### 10-gate hint 3

Part B first lines: `induction xs with` and `induction n with`. In the step of `sumEven_eq`, `simp only [sumEven, Nat.mul_add, Nat.add_mul] at ih ⊢` puts both sides in terms of the same atoms. For `not_prime_299`: `intro h`, then use `h.2` at the divisor 13, with `(by decide)` for each closed side condition.

### 10-gate hint 4

The reference is `solutions/chapters/10-automation/gate/ToolTerritory.lean`. Part C's answer is in `solutions/chapters/10-automation/gate/ANSWERS.toml`, and the state it comes from is pinned in `solutions/chapters/10-automation/gate/residue/ResiduePin.lean`.

### 10-gate paper rubric

1. **Prose induction (4 points).** One point each: the base case states `sumEven 0 = 0 = 0 · 1`; the step names its assumption `sumEven n = n(n + 1)` and its target `sumEven (n + 1) = (n + 1)(n + 2)`; it uses the second equation of `sumEven`; the algebra is a chain such as `2(n + 1) + n(n + 1) = (n + 1)(2 + n) = (n + 1)(n + 2)`, one rule per link (distributivity, then commutativity of `+`).
2. **What `omega` did (2 points).** The goal before `omega` was linear in a few atoms, such as `k * k`, `sumEven k` and `k`, with the products already multiplied out; a weak answer says "`omega` does arithmetic" without naming an atom or why the multiplying-out step came first.
3. **Why one tactic and not another (2 points).** Each of the two goals is classified by shape (closed, linear, rewrite) and paired with a tactic from this chapter that fails on it, with the reason: for example, `decide` refuses a goal with a free variable, and `omega` cannot read list membership or `f (a + 0)`.
4. **The prime (2 points).** The recursion limit is a limit of the procedure, not evidence about 299; the proof names the divisor 13, which a reader checks by one multiplication.

A strong answer quotes the goal it reasons about from the Infoview rather than retyping a guess.

### 10-gate-twin hint 1

Part A: for each goal, say in words what kind of claim it is before you pick a tactic. Does it mention a variable? Is it arithmetic, or a fact about lists or a definition? Part B: two statements hold for every shelf or every number, and one says a particular number is not prime. Part C: `simp` rewrites until no lemma in its set applies, and it can decide a closed comparison such as `25 < 10`.

### 10-gate-twin hint 2

The same territories as the gate: `decide` for closed claims, including a bounded `∀ c ∈ list`; `omega` for linear arithmetic over `Nat` and `Int`, with `%` by numerals and truncated subtraction; `simp`, `simp [h]` and `simp [f]` for list lemmas, hypotheses and definitions. Part B: induction; in the step of `two_mul_sumThrees`, multiply out the products so that both sides use the same atoms before `omega`. For the prime, name a divisor. Part C: after `simp` unfolds `countBelow` on `25 :: shelf`, which branch of `if 25 < 10 then 1 else 0` is left, and does `simp` stop there?

### 10-gate-twin hint 3

Part B first lines: `induction xs with` and `induction n with`. In the step of `two_mul_sumThrees`: `simp only [sumThrees, Nat.mul_add, Nat.add_mul] at ih ⊢`. For `not_prime_323`: `intro h`, then use `h.2` at the divisor 17.

### 10-gate-twin hint 4

The reference is `solutions/chapters/10-automation/gate/twin/ToolTerritoryTwin.lean`. Part C's answer is in `solutions/chapters/10-automation/gate/twin/ANSWERS.toml`, and the state it comes from is pinned in `solutions/chapters/10-automation/gate/residue/ResiduePin.lean`.

### 10-gate-twin paper rubric

1. **Prose induction (4 points).** One point each: the base case states `2 · sumThrees 0 = 0 = 3 · 0 · 1`; the step names its assumption `2 · sumThrees n = 3n(n + 1)` and its target `2 · sumThrees (n + 1) = 3(n + 1)(n + 2)`; it uses the second equation of `sumThrees`; the algebra is a chain such as `2 · (3(n + 1) + sumThrees n) = 6(n + 1) + 3n(n + 1) = 3(n + 1)(2 + n) = 3(n + 1)(n + 2)`, one rule per link.
2. **What `omega` did (2 points).** The goal before `omega` was linear in a few atoms with the products multiplied out; a weak answer names no atom.
3. **Why one tactic and not another (2 points).** Each of two goals is classified by shape and paired with a tactic that fails on it, with the reason.
4. **The prime (2 points).** The recursion limit is a limit of the procedure, not evidence about 323; the proof names the divisor 17, which a reader checks by one multiplication.
