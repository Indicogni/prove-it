---
id: 01-05
title: A test is a theorem about one input
minutes: 43
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [rfl, decide (plain)]
constructs: ["#guard", example, theorem, by, :, =, ==, rfl]
requires: []
lens: both
lab: proof-theater
lab_model: 01-values-types-functions/examples/DoubleTests
figures: [I1, I195, I197]
recall: [01-04-a, 01-03-b, 00-01-a]
skills: [reading-goals, adversarial-inputs]
milestone: 1
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: one on implicit arguments ({{lesson 01-04}}), one on functions ({{lesson 01-03}}), and the forty evaluations of Euler's polynomial ({{lesson 00-01}}). The last one matters most today. Forty evaluations said nothing about the forty-first input. This lesson asks what a test does say, once you write it as a theorem.

## COMMIT

So far you have checked values by reading what `#eval` prints. In this lesson Lean does the checking. A line such as `example : double 3 = 6 := by decide` states a claim, the equation `double 3 = 6`, and asks Lean to settle it with `decide`, a step that works the claim out by computing. You meet each word of that line in REASON. The first prediction is about a claim that is false.

```commit
id: a
kind: choice
prompt: `double n` is `n + n`. Lean checks the line `example : double 3 = 7 := by decide`. What happens?
choice: x | Lean accepts it: the equation works out to `false`, a value like any other. | misc=M4
choice: z | Lean accepts it, with a warning that the test failed, as for `sorry`. | misc=test-failure-warning
choice: w | Lean prints `false` beside the line and carries on, as `#eval` does. | misc=decide-returns-false
choice: y | Lean refuses it: the claim is false, so the file has an error. | correct
feedback: x | After the colon stands a claim to be proved, not a value to compute. A false claim has no proof, so there is nothing for Lean to accept. `double 3 == 7` is a different expression, as the misconception note below shows.
feedback: y | Right. `decide` computes `double 3`, gets 6, and finds the claim false. A false test is an error, never a warning.
feedback: z | `sorry` is a hole someone left on purpose, and Lean warns about it. A proof that fails is not a hole. It is an error, and the file does not check.
feedback: w | `#eval` prints a value. `decide` has to produce a proof of the claim; for a false claim there is none to produce, so it reports an error instead of a value.
```

The second prediction is about many tests at once. `sumTo n` adds 0 + 1 + … + n one number at a time, and `triangle n` is the closed form n(n + 1)/2, written `n * (n + 1) / 2`. It is exact: n(n + 1) is always even, so the division loses nothing, as long as the product comes before the division. If you did the math Core exercise of {{lesson 01-03}}, you wrote this function there.

```commit
id: b
kind: choice
prompt: `sumTo n` adds 0 + 1 + … + n, and `triangle n` is n(n + 1)/2. `#guard` confirms `sumTo n == triangle n` for every n from 0 to 100. What is now established?
choice: x | `sumTo n = triangle n` for every natural number n. | misc=M2
choice: y | The equation for n from 0 to 100, and nothing about larger n. | correct
choice: z | The equation for every n up to the size where the numbers become too large. | misc=tests-up-to-limit
choice: w | Nothing at all, since `#guard` is not a proof. | misc=tests-worthless
feedback: x | A hundred and one passing tests settle a hundred and one equations. Euler's polynomial passed forty tests and failed the forty-first; nothing about n = 101 follows from the inputs before it.
feedback: y | Right. Each test settles its own input. The claim for every n is a theorem that needs a proof, and that proof needs induction (chapter 08).
feedback: z | `Nat` has no size limit, and the tests stop at 100 because the line asks for 0 to 100, not because the numbers grow too large. Every input from 101 on is untested.
feedback: w | `#guard` proves nothing for every n, but each passing check is real evidence: Lean ran the code at that input and got `true`. The 101 equations hold.
```

## LAB

:::lab proof-theater model=01-values-types-functions/examples/DoubleTests caption="What you're looking at: three tests written as theorems, about double and sumTo. The source pane holds the file; the state pane shows what Lean has left to prove before each step and after it."
Switch on **Predict mode** and press **Next**. Before each step, the theater asks how many goals are left after it; answer, then compare. Read each state aloud with the card from {{lesson 00-03}}: `⊢` is read "the goal is", so you read the first state as "the goal is: double three equals six". The proofs are the one word after `by`. Do not worry yet about what `decide` and `rfl` do inside; REASON opens both. Then look at the third test: it compares with `<` (read "is less than") instead of `=`.
:::

:::fold Write something before opening: how many goals are left after the one step of the first test?
{{fact 01-values-types-functions/examples/DoubleTests#t1 goals_after}}. Each test starts with the claim itself as its goal, and the one step after `by` closes it: after the step, Lean shows {{goals 01-values-types-functions/examples/DoubleTests@t1}}. IN YOUR EDITOR shows the goal before the step.
:::

:::reveal a
Lean refuses it. `decide` computes `double 3`, gets 6, finds that `double 3 = 7` is false, and reports an error; the file does not check. Here is the line from `demos/TestAsTheorem.lean`, with Lean's message in the comment above it. As in every demo, `#guard_msgs` fails the course's build if Lean ever prints something else:

```lean
/--
error: Tactic `decide` proved that the proposition
  double 3 = 7
is false
-/
#guard_msgs in
example : double 3 = 7 := by decide
```

A **proposition** is a claim that is true or false, such as `double 3 = 7`. The message does not say "test failed, carrying on". A claim is proved or it is not, and a false one never is.
:::

:::misconception M4 src=chapters/01-values-types-functions/demos/EqualsTwoWays.lean
`double 3 = 6` and `double 3 == 6` look alike, and Lean gives them different types. `#check` shows the type of an expression:

```lean
/-- info: double 3 = 6 : Prop -/
#guard_msgs in
#check double 3 = 6

/-- info: double 3 == 6 : Bool -/
#guard_msgs in
#check double 3 == 6
```

`==`, read "test-equals" (its library name is `beq`), computes a `Bool`, the value `true` or `false`. `=`, read "equals", builds a `Prop`, a proposition: a claim that may have a proof. A false proposition has no proof, which is why `decide` stops with an error instead of answering `false`. Chapter 03 explains `Prop`.

The symbol alone does not decide what happens. Give `#eval` or `#guard` a claim, and they decide it: they work out whether it is true, as `decide` does, and still build no proof. {{lesson 01-02}}'s comparisons were claims of this kind; `#eval` printed their answers as `true` or `false`.

```lean
-- Given a claim, `#eval` and `#guard` decide it, as `decide` would, and build no proof.
/-- info: false -/
#guard_msgs in
#eval double 3 = 7

#guard double 3 = 6
```

The difference that matters is between running a check and building a proof, not between `=` and `==`.
:::

:::reveal b
The 101 equations, from 0 to 100, and nothing about larger n. The sweep is one line of `demos/ForEveryInput.lean`; `List.range 101` is the list of the numbers from 0 to 100, and `.all` asks whether the test holds at each of them:

```lean
#guard (List.range 101).all (fun n => sumTo n == triangle n)
```

It passes. Now ask `decide` the question for every `n` at once:

```lean
/--
error: Expected type must not contain free variables
  sumTo n = triangle n

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
example (n : Nat) : sumTo n = triangle n := by decide
```

A **free variable** is a name such as `n` that stands for an unknown value. `decide` computes, and it cannot compute with a number it does not know. The hint offers an option; it is not the fix here, because no finite computation tries every natural number.
:::

:::misconception M2 src=chapters/01-values-types-functions/demos/ForEveryInput.lean
A passing test suite is not almost a proof. Each test settles its own input. The claim "for every n" is a theorem about infinitely many inputs, and a hundred and one checks are as far from it as one check is.
:::

:::figure I1 caption="What you're looking at: chapter 00's picture again. A test marks the inputs it tried; a proof covers every input inside the fence its statement draws. A sweep from 0 to 100 is still a row of dots." misread="a proof covers every input you had in mind, whatever its statement says"

## REASON

### A test that stops the build

If you picked "accepts it with a warning, as for `sorry`", you treated a test as advice. This lesson's tests are not advice: a failure stops the build.

The plainest one is `#guard` (read "guard"). It takes a yes-or-no expression, evaluates it as `#eval` would, and stops the build unless the answer is `true`. From `demos/GuardTests.lean`, a test that passes prints nothing:

```lean
#guard double 3 == 6
```

A test that fails stops the build with an error:

```lean
/--
error: Expression
  double 3 == 7
did not evaluate to `true`
-/
#guard_msgs in
#guard double 3 == 7
```

:::familiar code
`#guard` is an assertion in a unit test: run the code at one input and fail loudly on a wrong answer. `==` is the comparison you know; it returns `true` or `false`.
:::

`#guard` runs code. It takes a test-equals, `==`, or a claim it can decide, and either way it builds no proof. The rest of this lesson builds proofs, and the difference between running and proving is the whole lesson:

:::figure I197 caption="What you're looking at: double 3 == 6 is a Bool that running code computes; double 3 = 6 is a claim, a Prop, proved only by a proof the kernel accepts. #eval and #guard decide a claim without proving it." misread="`=` and `==` are two spellings of one test"

### The same test as a claim with a proof

Now the same test in a second form, from `demos/TestAsTheorem.lean`:

```lean
example : double 3 = 6 := rfl

example : double 3 = 6 := by rfl

example : double 3 = 6 := by decide
```

Read the first line word by word. `example` says "here is a claim and its proof; check both, then forget them". `double 3 = 6` is the claim. The colon is read "has type", as in `n : Nat`: here the type is the claim, and the proof after `:=` (read "is defined as") is a value of that type. For now, read `example : P := p` as "p is a proof of P"; chapter 03 explains why a claim can be a type.

The three lines prove the same claim in three ways:

| The line ends | What it is | How it works |
|---|---|---|
| `:= rfl` | the proof written directly | `rfl` is a ready-made proof that x = x; Lean accepts it when both sides compute to the same x |
| `:= by rfl` | a tactic that builds the same proof | `by` switches to **tactics**: steps that build the proof for you, as in {{lesson 00-03}} |
| `:= by decide` | a tactic that computes the answer | `decide` works the yes-or-no question out, and hands over a proof when the answer is yes |

A test you want to keep gets a name. `theorem` is `example` with a name, and `#check` then shows the claim the name proves:

```lean
/-- A test with a name. -/
theorem double_three : double 3 = 6 := by decide

/-- info: TestAsTheorem.double_three : double 3 = 6 -/
#guard_msgs in
#check double_three
```

### Two ways to build the proof

{{tactic rfl}} (read "refl", short for reflexivity: everything equals itself) proves an equation whose two sides compute to the same value. Lean works out `double 3` to `3 + 3` and then to `6`, finds the right side already `6`, and accepts. {{tactic decide}} works on a yes-or-no question with no free variables, such as `double 3 = 6` or `3 < sumTo 3`, that Lean has an algorithm to decide: it computes the answer, and when the answer is yes it hands over a proof.

Both build a proof, and the kernel checks it as it checks every proof. The kernel is Lean's small checker from {{lesson 00-04}}: a short program that checks finished proofs one rule at a time, small enough that people can read it, and the one part of Lean that a proof must convince. For `decide` that means the kernel repeats the computation itself. `#guard` runs the code and builds no proof at all. That is the difference that matters:

:::figure I195 caption="What you're looking at: three ways to check a computation. #guard runs the code and builds no proof; rfl and decide each build a proof the kernel checks; none of them settles sumTo n = triangle n for every n." misread="`decide` can prove any true statement about numbers"

:::lean src=chapters/01-values-types-functions/demos/DecideLimits.lean
`#guard` evaluates by running code; `decide` builds a proof the kernel checks, and fails where Lean will not unfold a definition while it elaborates.
:::

### Why write a test as a theorem

`#guard` is shorter, so why write a test the long way? Three reasons, and each one grows in later chapters.

- **Who checks it.** A theorem is checked by the kernel, the same small checker that checks every proof in Lean. `#guard` trusts the code that runs it, Lean's compiler and evaluator; the kernel never sees it.
- **What you can do with it.** A theorem has a name and a statement, so later proofs can use it. Later proofs are built out of named facts like `double_three`.
- **What it can say.** A theorem is a statement, and a statement can have a variable in it. `#guard` needs a value to run, so it cannot say "for every n". This lesson's theorems have no variables; later ones do.

`#guard` keeps its place: it runs the code through Lean's compiler and evaluator, so it handles computations that `decide` gives up on, as the deeper fold in the next section shows.

### Reading the three refusals

The false test `double 3 = 7` fails all three ways, and each message tells you something. The tactic `rfl` says what it compared, and prints the goal it was given:

```lean
/--
error: Tactic `rfl` failed: The left-hand side
  double 3
is not definitionally equal to the right-hand side
  7

⊢ double 3 = 7
-/
#guard_msgs in
example : double 3 = 7 := by rfl
```

:::fold Write something before opening: what does the term `rfl`, written after `:=` without `by`, say about the same claim?
A type mismatch:

```lean
/--
error: Type mismatch
  rfl
has type
  ?m.7 = ?m.7
but is expected to have type
  double 3 = 7
-/
#guard_msgs in
example : double 3 = 7 := rfl
```

`rfl` is a proof that something equals itself; `?m.7` is a placeholder for that something. No single value fits both sides of `double 3 = 7`.
:::

"Definitionally equal" means: equal once every definition is unfolded and every computation done. `decide` gave the third message, in commit a: the proposition is false. None of the three gives partial credit. A proof checks, or the file has an error.

### Where each one works

`rfl` proves that two sides are the same value, as in an equation. `3 < sumTo 3` claims that the left side is smaller, so `rfl` refuses it; its message reads the claim as if it asked for equal sides (`demos/RflOrDecide.lean`):

```lean
/--
error: Tactic `rfl` failed: The left-hand side
  3
is not definitionally equal to the right-hand side
  sumTo 3

⊢ 3 < sumTo 3
-/
#guard_msgs in
example : 3 < sumTo 3 := by rfl
```

`decide` closes it, as the third test in the LAB showed. But `decide` needs a claim with no free variables, as reveal b showed; a bounded one, as in "every n below 5", is fine, because it leaves finitely many cases. It also has limits on how much it will compute, which the fold below shows. Treat `decide` as a black box with a named territory: yes-or-no questions Lean has an algorithm to decide, with no free variables, about small data. Lean calls such a question `Decidable`, and {{lesson 10-02}} opens the box. The three side by side:

| | `#guard` | `rfl` | `decide` |
|---|---|---|---|
| takes | a `Bool`, or a claim Lean can decide | a claim whose two sides should be the same value | a yes-or-no claim with no free variables |
| builds | no proof: it runs code | a proof | a proof |
| checked by | the code that runs it | the kernel | the kernel |
| refuses | anything it cannot run, such as a variable | sides that differ, and claims such as `<` | free variables, long computations, sealed definitions (definitions Lean will not unfold while it checks; see the fold below) |

:::deeper
`demos/DecideLimits.lean` checks two things with `#guard` and with `decide`. `#guard` handles both; `decide` handles neither:

```lean
#guard sumTo 1000 == 500500

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : sumTo 1000 = 500500 := by decide
```

The sum has too many steps for the way `decide` unfolds it. The second case is a greatest common divisor computed by repeated subtraction, `gcdSub`. `#guard gcdSub 12 18 == 6` passes, while `decide` reports that it "failed to reduce" the claim to `true` or `false`. `gcdSub` is defined by well-founded recursion, a measure that decreases, and Lean seals such definitions (marks them irreducible), so `decide`'s own evaluation stops at `gcdSub` and never builds a proof. The kernel is not the obstacle: `decide +kernel`, which hands the computation straight to the kernel, succeeds (`demos/DecideLimits.lean`).
:::

### What a test cannot say

Why can no computation settle every `n`? Step through `sumTo 3`, which unfolds one line of the definition at a time, then `sumTo n`, where `n` is a variable:

:::lab evaluation-stepper model=01-values-types-functions/demos/SumToFrames caption="What you're looking at: sumTo 3 unfolds to a number, one line of the definition per frame; sumTo n is stuck at its first frame, because which line applies depends on whether n is 0. Lean's failed rfl is shown."
Press **Next** through the first trace, then open the second and read Lean's message.
:::

:::two-handed code name="the double tests"
`double_three` and the other tests in the LAB are unit tests with a proof attached. Each one settles one input and is silent about the rest. `double_three` says nothing about `double 4`. A test of `average` at 4 and 7 says nothing about `average 10 20`, and the code Core exercise shows a bug that one passing test hides. To claim something about every input, you need a statement with a variable in it, and a proof that covers every value of that variable.
:::

:::two-handed math name="the triangle numbers"
The sweep of reveal b checked `sumTo n = triangle n` at 101 inputs; at 100 both sides are {{fact 01-values-types-functions/demos/ForEveryInput#sumTo100 eval}}. The statement for every n is older than any computer, and its proof is an argument, not a computation; the story credits the young Gauss with it: write 0 + 1 + … + n, and under it the same sum backwards, n + … + 1 + 0. Each of the n + 1 columns adds up to n, so twice the sum is n(n + 1). No number of tests replaces that argument. Lean can check it too, once it has induction (chapter 08).
:::

:::paper
double 3 = 6. By the definition of double, double 3 = 3 + 3, and 3 + 3 = 6.

That is the whole proof: "by computation". `rfl` and `decide` are the machine form of those two words. The kernel repeats the computation and agrees.
:::

:::familiar math
On paper you would not call `double 3 = 6` a theorem; it is a calculation. Lean makes no such distinction: a checked computation is a proof, and the claim it proves is a theorem about one input.
:::

:::from-code
A unit test is a theorem about one input, and `#guard` is the unit test without the theorem. Property-based tests run the code on many random inputs; they sample more, and they are still samples. A theorem with a variable, proved, is what "for all inputs" means.
:::

:::from-math
A theorem about one input is a computation, and the kernel replays it. The universal statement is the theorem you want, and every test is a single instance of it. A thousand instances do not prove the universal statement, however tempting the pattern.
:::

:::deeper
Some claims with a variable do follow by computation. `demos/RflUnfolds.lean` proves `double n = n + n` for every `n` with `rfl`:

```lean
example (n : Nat) : double n = n + n := rfl
```

Unfolding `double` needs no particular value of `n`: the definition says `double n` is `n + n`, whatever `n` is. `sumTo n = triangle n` is different, because unfolding `sumTo n` needs to know whether `n` is 0.
:::

:::not-proved
`double_three` establishes `double 3 = 6`, at the input 3 only. It says nothing about `double 4` or any other input. It trusts the definition of `double` as written: if `double` were defined wrongly, the test would check the wrong function. It checks the definition inside Lean, the model, not a compiled program that runs elsewhere. Axioms it uses: {{fact 01-values-types-functions/examples/DoubleTests axioms}}.
:::

## IN YOUR EDITOR

Open `chapters/01-values-types-functions/examples/DoubleTests.lean` and put the cursor on line {{fact 01-values-types-functions/examples/DoubleTests#t1 line}}, the `decide` line of `double_three`, at its start. The Infoview shows the goal before the step:

:::state 01-values-types-functions/examples/DoubleTests@t1 before

Move the cursor to the end of the line and the goal is gone. Change the right side of `double_three` from `6` to `7`, read what Lean says, then undo the change. Then check this lesson's exercises from the repository root:

```sh
./prove check 01-05
```

To check the worked file on its own, run `./prove check chapters/01-values-types-functions/examples/DoubleTests.lean`. You should see:

:::expected 01-values-types-functions/examples/DoubleTests

## PRACTICE

**Warm-up** (`01-05-ex1`, four tests, two tactics): four tests of `double`, `sumTo` and `average`, written as theorems. Each proof is one step, `rfl` or `decide`; try `rfl` first, and use `decide` where it fails. In the browser: {{live 01-values-types-functions/exercises/05-ex1-four-tests-two-tactics/FourTests}}

**Core, code** (`01-05-ex2`): a teammate's `averageBuggy` forgot its parentheses. Find a test it passes anyway, a test that catches it, and write down what it really returns at 4 and 7. In the browser: {{live 01-values-types-functions/exercises/05-ex2-the-test-that-catches-the-bug/AverageBug}}

**Core, math** (`01-05-ex2m`): a student's closed form for 0 + 1 + … + n passes two tests. Prove the two tests, then find an input where the formula is wrong. In the browser: {{live 01-values-types-functions/exercises/05-ex2m-a-formula-that-passes-even-tests/StudentFormula}}

Do either Core variant; both count.

**Stretch** (`01-05-ex3`, off the clock): chapter 00's `isPrime` tries every divisor. Choose how far a faster test needs to look, and pass hidden tests that compare the two on 0 to 1000 and time the fast one on a thirteen-digit prime.

You write numbers and the one-word proofs `rfl` and `decide`; the statements, with their operators, are supplied. In the Warm-up the check asks for `rfl` on every equation, since telling `rfl` and `decide` apart is the point.

:::exercises

## EXPLAIN IT

Open `chapters/01-values-types-functions/NOTES.md` (run `./prove notes 01` first if it does not exist yet) and answer the three prompts under 01-05, about `buggy_4_7` from the code Core exercise or `agree_at_4` from the math one:

1. What I proved, and why the statement says what I meant.
2. Which hypothesis or definition, if changed, breaks it.
3. What this proof does not establish.

The theorem has no hypotheses, so for the second prompt ask which definition it depends on. Compare your answers with "01-05 check your explanation" in `chapters/01-values-types-functions/HINTS.md`.

## YOUR THEOREM

This is milestone 1 of your own theorem, which comes back at seven more points of the course and ends in milestone 8, the capstone `capstones/your-theorem/`, where the claim becomes a project of your own. Pick a function or a claim from your own work or coursework: a fee rule, a rounding helper, a formula from a course you took.

1. From the repository root, run `./prove my-proofs init`. It copies a starter folder to `my-proofs/`, which git ignores. Among the files it copies are `MyProofs.lean`, a file with one example claim, and `MILESTONES.md`, with a heading for each milestone; the others describe the folder and come back at later milestones.
2. Open `my-proofs/MyProofs.lean`. Keep its `namespace MyProofs` and `end MyProofs` lines, and replace the example between them with one `def` for your function or formula. The example shows the shape: a `def`, a `#guard` line and a test written as a theorem.
3. Below the `def`, write three tests as theorems, each proved by `rfl` or `decide`. Pick inputs where the function might surprise you: 0, a boundary, a value where `Nat` subtraction stops at zero or division rounds down.
4. Add one `#guard` line that sweeps a range of inputs, as reveal b did.
5. Run `./prove check my-proofs/MyProofs.lean`.

In `my-proofs/MILESTONES.md`, under "1 · 01-05: a test", write which inputs your tests do not cover, and what claim about every input you would like to prove instead. Milestone 2 ({{lesson 03-04}}) states that claim. Keep this folder in a private repository, never in a public fork ({{lesson 00-05}}).

## CARDS

```card
id: 01-05-a
q: What happens to `example : double 3 = 7 := by decide`?
a: An error: decide reports that the proposition is false. A false test is never accepted.
```

```card
id: 01-05-b
q: `#guard` checks `sumTo n == triangle n` for n from 0 to 100. What is established?
a: Those 101 equations only; every n needs a proof (induction, chapter 08).
```
