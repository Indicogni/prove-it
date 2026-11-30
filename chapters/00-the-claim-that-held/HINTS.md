<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 00 · The claim that held for forty cases

Four hints for every exercise and for the AI item. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the task in plain words.
- **Hint 2** names the idea from the lesson that the task uses.
- **Hint 3** gives the first step, or the key number to try.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

Each lesson also has a "check your explanation" section: a good answer and a weak answer to the three EXPLAIN IT prompts in `NOTES.md`, and why the weak one is weak. You grade your own notes; nobody else does. Write yours before you read these.

## 00-01 · Forty tests and a counterexample

### 00-01-ex1 hint 1
`secondPoly n` is 2n² + 29. Find the smallest natural number n (0, 1, 2, …) where `isPrime (secondPoly n)` is `false`, and write that one number in the GAP. You write no proof. If the check fails, its message names the expression that did not evaluate to `true`; the sentence after that, about keeping theorem statements as given, is meant for items with theorems, and this item has none.

### 00-01-ex1 hint 2
Use the question from the lesson: which input makes every part of the sum share a factor, as 41 did for Euler's polynomial? Then check every smaller input too: an argument about one input says nothing about whether an earlier input already failed for another reason. The comment in the file shows the line from the chapter's hook that checks every input below a bound at once.

### 00-01-ex1 hint 3
Try n = 29: 2 ⋅ 29 ⋅ 29 + 29 = 29 ⋅ (2 ⋅ 29 + 1). Then, in the browser version, evaluate the hook's line with 29 as the bound, to see whether any smaller input fails first.

### 00-01-ex1 hint 4
The full solution is `solutions/chapters/00-the-claim-that-held/exercises/01-ex1-first-failure/FirstFailure.lean`, and `EXPLAIN.md` beside it says why the answer is right.

### 00-01 check your explanation
**A good answer, about `isPrime` and `secondPoly`:**

- *What this code computes, in my own words:* "`secondPoly n` is 2n² + 29. `isPrime n` answers yes when n is at least 2 and none of the numbers from 2 up to n − 1 divides it; it finds out by trying every one of them."
- *On which inputs it might surprise me:* "`isPrime` says no for 0 and 1, which matches the usual meaning of prime but might surprise someone reading only 'no divisor from 2 to n − 1'. It tries every candidate, so for large n it gets slow. And `secondPoly` gives primes for a long run and then, at n = 29, a multiple of 29."
- *What a test of it can and cannot tell me:* "A test tells me the answer at the inputs it tries, exactly. It cannot tell me anything about an input it did not try: twenty-nine passing inputs did not show that the thirtieth fails. An argument about the formula's shape, like 'every part is a multiple of 29', can settle an input without running it."

**A weak answer:** "It checks whether the polynomial is prime. It surprised me at 29. Tests show it works."

**Why it is weak:** it does not say what `isPrime` does for 0 and 1 or how it finds its answer, it names a surprise without its reason (29 divides every part of the sum), and "tests show it works" is the belief this lesson takes apart: tests show the answers at the inputs they tried, and nothing else.

## 00-02 · A failed proof names the input nobody tested

### 00-02-ex1 hint 1
You need three integers from 0 up, for `lo`, `hi` and `x`, such that `clamp lo hi x` comes out above `hi`, and not the lesson's own 10, 5 and 3. The random tests never found such numbers. Lean's message from the failed proof says where they are. If the check fails, its message names the expression that did not evaluate to `true`; the sentence after that, about keeping theorem statements as given, is meant for items with theorems, and this item has none.

### 00-02-ex1 hint 2
The message has two constraint lines. Put the inputs back in place of the letters, using the `where` block: the first line says lo is greater than x, and the second says lo is greater than hi. Your three numbers must meet both lines at once. Figure I40 in the lesson draws that region: the hatched half of the input plane, where no test drew an input.

### 00-02-ex1 hint 3
Start with x = 0, as the README suggests. The first line of the message then asks for lo above 0, and the second for hi below lo. Pick such numbers, then work out by hand which branch of `clamp` runs, and compare the result with `hi`.

### 00-02-ex1 hint 4
The full solution is `solutions/chapters/00-the-claim-that-held/exercises/02-ex1-an-input-nobody-tested/UntestedInput.lean`, and `EXPLAIN.md` beside it says why the answer is right.

### 00-02 check your explanation
**A good answer, about `clamp`:**

- *What this code computes, in my own words:* "`clamp lo hi x` moves x into the range from lo to hi: if x is below lo it returns lo, if x is above hi it returns hi, and otherwise it returns x. When lo is greater than hi there is no such range, but the function still returns something: the result of whichever test comes out true first."
- *On which inputs it might surprise me:* "Inputs with lo greater than hi. If x is also below lo, `clamp` returns lo, which is above hi, so 'the result is never above hi' fails; lo = 10, hi = 5, x = 3 is one such input. The function itself never complains about these inputs."
- *What a test of it can and cannot tell me:* "A test tells me the result for the input it tries. A thousand random tests, with every branch run, told me nothing about lo greater than hi, because the generator never produced such an input. The failed proof attempt pointed to that region, and one evaluation there confirmed the failure."

**A weak answer:** "`clamp` keeps x between lo and hi. It passed a thousand tests and every branch ran, so it works."

**Why it is weak:** it describes what `clamp` is meant to do rather than what the code does, it names no input that might surprise, and it treats the number of tests and branch coverage as evidence about inputs the tests never produced.

## 00-03 · Your first proof, step by step

### 00-03-ex1 hint 1
Three of the four claims about `midpoint` hold for every input; one does not. Name that claim (a number from 1 to 4) and give one input, `lo` and `hi`, two integers from 0 up, where the claim's "if" part is true and its conclusion is false. If the check fails, its message names the expression that did not evaluate to `true`; the sentence after that, about keeping theorem statements as given, is meant for items with theorems, and this item has none.

### 00-03-ex1 hint 2
The midpoint is rounded down, and rounding down moves it toward `lo`, never toward `hi`. An input counts only if it meets the claim's condition: for a claim that starts "if `lo` is below `hi`", `lo` must really be below `hi`, or the claim holds there with nothing to check. Lean's failed attempt lists the conditions such an input meets; read them with the `where` part, as in lesson 00-02. In it, c is (a + b) / 2 rounded down, so the last line, `0 ≤ a + b - 2*c ≤ 1`, says that 2c is a + b or one less. The other two lines say that c is at most `lo` and that `hi` is at least `lo + 1`. Put the three together: `hi` must be exactly `lo + 1`.

### 00-03-ex1 hint 3
Try two neighbouring numbers, such as 3 and 4, on the claims whose conclusion uses `<`.

### 00-03-ex1 hint 4
The full solution is `solutions/chapters/00-the-claim-that-held/exercises/03-ex1-four-claims-about-a-midpoint/MidpointCheck.lean`, and `EXPLAIN.md` beside it explains the answer.

### 00-03 check your explanation
**A good answer, for `midpoint` and `holdsAt`:**

- *What this code computes, in my own words:* "`midpoint lo hi` adds the two numbers and halves the sum, dropping any half, so the midpoint of 3 and 4 is 3, not 3.5. `holdsAt k lo hi` takes a claim number and one input and says whether that claim is true at that input. When the claim's 'if' part is false at the input, it says true."
- *On which inputs it might surprise me:* "Neighbours such as 3 and 4: the midpoint lands on `lo`, so 'the midpoint is above `lo`' fails there. And inputs with `lo = hi`: a claim that starts 'if `lo` is below `hi`' has a false 'if' part, so `holdsAt` says true although nothing about the midpoint was tested."
- *What a test of it can and cannot tell me:* "One evaluation of `holdsAt` settles one claim at one input. A `false` refutes the claim; a `true` says nothing about the next input. That the other three claims hold for every input comes from Lean's three proof attempts that closed, not from any number of evaluations."

**A weak answer:** "`midpoint` finds the middle of two numbers, and `holdsAt` checks whether a claim is true."

**Why it is weak:** "the middle" leaves out the rounding, which is exactly where the surprise is; and "checks whether a claim is true" hides that `holdsAt` looks at one input only, and says true whenever the claim's condition is false.

## 00-04 · Who checks the checker

Lesson 00-04 has no exercise of its own. Its practice is the AI item `00-ai1`, whose hints are at the end of this file.

### 00-04 check your explanation
**A good answer, for `demos/ProvedForSomeInputs.lean`:**

- *What this code computes, in my own words:* "`clamp lo hi x` returns lo when x is below lo, hi when x is above hi, and x otherwise. When lo is at most hi, that forces x into the range from lo to hi. When lo is above hi there is no such range, and the first test wins: an x below lo gives back lo, which is above hi."
- *On which inputs it might surprise me:* "Inputs with lo above hi and x below lo, such as `clamp 10 5 3`: the result is lo, above hi. The theorem `clamp_le_hi` says nothing about them, because its assumption `h : lo ≤ hi` leaves them out."
- *What a test of it can and cannot tell me, next to what the theorem tells me:* "A test settles the one input it tries, and one failing test refutes a claim; it says nothing about inputs it did not try. The theorem covers every input with lo at most hi, infinitely many, and no input with lo above hi. Neither tells me whether callers ever pass lo above hi, or that the compiled program behaves like the definition."

**A weak answer:** "`clamp` keeps x between lo and hi, and Lean proved it, so it is correct."

**Why it is weak:** it drops the assumption. "Between lo and hi" means nothing when lo is above hi, and the proof covers only inputs with lo at most hi. It names no input that surprises, and it reads "Lean accepted it" as "the code is correct" (M1): Lean checked the proof of the statement as written, not the code against what you meant.

## 00-05 · Your workbench and how this course works

### 00-05-ex1 hint 1
The `#eval` line asks Lean to compute one number and show it. Read that number in the Infoview, write it in place of `sorry` in `infoviewAnswer` (a natural number), and delete the `-- GAP` marker on that line. Leave every other line as it is. Write a number, not the name `infoviewAnswer`; if the check reports a crash at the `#eval` line, look at your gap first. If the check fails, its message names the expression that did not evaluate to `true`; the sentence after that, about keeping theorem statements as given, is meant for items with theorems, and this item has none.

### 00-05-ex1 hint 2
The Infoview is the panel beside the file that shows what Lean says about the line under your cursor: proof states, messages, and the results of `#eval` lines. In VS Code it opens when you open a `.lean` file; if it is closed, open the command palette (Ctrl+Shift+P, or Cmd+Shift+P on a Mac) and run **Lean 4: InfoView: Toggle InfoView**. The workbench card in lesson 00-05, and in full in `CONCEPTS.md`, lists the other editor moves.

### 00-05-ex1 hint 3
The line to read is the one that starts with `#eval`. Put the cursor at the end of that line; the Infoview shows a single number. That number, and nothing else, goes into the gap.

### 00-05-ex1 hint 4
The full solution is `solutions/chapters/00-the-claim-that-held/exercises/05-ex1-your-workbench/Workbench.lean`, and `EXPLAIN.md` beside it says why copying the expression into the gap does not pass.

### 00-05 check your explanation
**A good answer, about the `#eval` line in `Workbench.lean`:**

- *What this code computes, in my own words:* "It goes through the inputs n = 0, 1, …, 199, works out Euler's polynomial n² + n + 41 at each, keeps the inputs where `isPrime` says the value is prime, and counts them. The answer is a count of inputs, not a yes or no."
- *On which inputs it might surprise me:* "From lesson 00-01 I know the values stop being prime at n = 40 and n = 41, so the count is below 200, and the failures need not stop there. `isPrime` tries every candidate divisor, so a much longer range would get slow. If someone changed 200 to another number, the answer in the gap would no longer match, because the gap holds a number, not the calculation."
- *What a test of it can and cannot tell me:* "Running it settles this one count, for exactly these inputs, as far as `isPrime` is right. It says nothing about n = 200 or beyond, and it does not explain why any value is or is not prime. It is evidence about the inputs it tried."

**A weak answer:** "It checks whether Euler's polynomial gives primes. It surprised me at 40. The test shows the formula mostly works."

**Why it is weak:** it misreads what the line computes (a count of inputs, not a yes or no), names a surprising input without its reason (at n = 40 the value is 41 ⋅ 41), and "mostly works" says nothing a reader can check: a run tells you the answers for the inputs it tried, and nothing about the others.

## 00-ai1 · Forty tests, called a proof

### 00-ai1 hint 1
The message says every n. What does the theorem's statement say? Lean accepted the theorem, so the question is not whether the proof is right. It is whether the statement Lean checked is the claim in the message. The sentence in a failed check about keeping theorem statements as given applies here: the assistant's theorem is locked; only `counterexample` is yours.

### 00-ai1 hint 2
Read the statement aloud: "for every n, if n < 40, then `isPrime (euler n)` is true". The part "if n < 40" is a hypothesis: the theorem says nothing about any input it leaves out. Evaluate `isPrime (euler n)` at the first input the hypothesis leaves out; step 3 of the README says how.

### 00-ai1 hint 3
Try n = 40. Work out 40² + 40 + 41 by hand too. Is it a square?

### 00-ai1 hint 4
The solved file is `solutions/chapters/00-the-claim-that-held/ai/1-forty-tests/EulerClaim.lean`, and the verdict with its evidence is `solutions/chapters/00-the-claim-that-held/ai/1-forty-tests/ANSWER.md`. Write your own verdict in `NOTES.md` before you open the answer.
