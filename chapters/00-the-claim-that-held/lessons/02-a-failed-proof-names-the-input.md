---
id: 00-02
title: A failed proof names the input nobody tested
minutes: 29
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 00-the-claim-that-held/demos/ClampNoGuard
figures: [I40]
recall: [00-01-a, 00-01-b]
skills: [evidence, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Two cards from {{lesson 00-01}} come back, about what a test settles and what a proof covers. Keep both in mind: in this lesson a test suite and a proof attempt disagree about the same function, and the disagreement is the lesson.

## COMMIT

In {{lesson 00-01}} the claim was about numbers. This one is about code. Here is a function, `clamp`, that forces a value into a range. It takes three inputs: a lower bound `lo`, an upper bound `hi`, and a value `x`. All three are **integers**, which Lean calls `Int`: …, −2, −1, 0, 1, 2, …, negative ones included. Lean's `Int` has no size limit. In words, `clamp lo hi x` does this:

- if `x` is below `lo`, the result is `lo`;
- otherwise, if `x` is above `hi`, the result is `hi`;
- otherwise, the result is `x` itself.

:::preview
This is the definition the whole lesson is about, as Lean reads it.

```lean
def clamp (lo hi x : Int) : Int :=
  if x < lo then lo else if hi < x then hi else x
```

`<` is read "is less than". Each `if` sends the code one of two ways. Each path the code can take is a **branch**, and `clamp` has three: the result `lo`, the result `hi`, and the result `x`.
:::

Functions like this guard real things: an index into an array, a price, a rate limit. One input on which `clamp` returns the wrong value is enough to read past the end of a buffer or to charge the wrong amount.

Recall the word **claim** from {{lesson 00-01}}: a sentence that is true or false. The claim about `clamp` is that its result is never above `hi`, for every input. Lean writes it `clamp lo hi x ≤ hi`, where `≤` is read "is at most".

Someone tested that claim. Their suite draws a thousand random inputs, runs `clamp` on each, and checks that the result is at most `hi`. Every branch ran: {{fact 00-the-claim-that-held/demos/ClampTests#below eval}} tests took the first branch, {{fact 00-the-claim-that-held/demos/ClampTests#above eval}} the second, and {{fact 00-the-claim-that-held/demos/ClampTests#inside eval}} the third. All of them pass.

```commit
id: a
kind: choice
prompt: clamp passed a thousand random tests of "the result is never above hi", and every branch of clamp ran. Which input would you try next to break the claim?
choice: x | A huge x, far above hi: failures hide at the extremes. | misc=extremes-break
choice: y | x exactly equal to lo, the boundary between two branches: off-by-one mistakes live at boundaries. | misc=boundary-breaks
choice: z | An input with lo greater than hi: no test said anything about how the two bounds relate. | correct
choice: w | None: a thousand passing tests that ran every branch leave nothing worth trying. | misc=M2
feedback: x | Large values are a good habit, and here they miss. When x is above hi and not below lo, clamp takes its second branch and returns hi, which is not above hi. A huge x breaks the claim only when lo is larger still, and then lo is greater than hi. The failure needs a relation between the inputs, not a large value.
feedback: y | Boundaries are worth a test, and here x = lo is safe: clamp returns lo when lo is at most hi, and hi otherwise, and neither is above hi. The failure needs a relation between the two bounds, not a boundary value of x.
feedback: z | Right. The suite's generator always put the smaller bound first, so every test had lo at most hi. Inputs with lo greater than hi are the one region the suite never visited. The LAB shows that Lean's proof attempt points to the same region.
feedback: w | A thousand passing tests settle a thousand inputs. They say nothing about inputs the generator never produces. A suite that passes is evidence about what it tried, not about every input.
```

```commit
id: b
kind: number
prompt: A proof about clamp must handle every input, so it works one branch at a time. Its first splitting step looks at clamp's first test, x < lo. How many cases are open right after that step?
answer: {{fact 00-the-claim-that-held/demos/ClampNoGuard#s2 goals_after}}
band: exact | Right: one case where x < lo holds and one where it does not. Each case carries its condition as an assumption, so the proof knows which branch it is in.
band: close | A count of cases is exact. The test x < lo has two outcomes, true or false, and the split keeps one case for each.
band: low | Zero would mean the split finished the work. A split never closes a case by itself: each outcome of the test becomes a case that still needs its own argument. | misc=split-closes
band: high | Too many. One split looks at one if, and makes one case for each outcome of that test. The second if of clamp waits until later. | misc=split-all-branches
band: other | If you said three, you split every branch of clamp at once. The split looks at one if; the second if is split later, inside the case where x < lo is false. If you said one, you kept only the branch that applies, but a proof does not know which branch applies: it must handle both. | misc=split-count-off
```

## LAB

A proof in Lean is a list of steps. After each step Lean shows the **proof state**: what you may assume so far, and what is still left to show. Proof Theater steps through a real proof attempt of the claim about `clamp`, with the states Lean printed. You only read here: this chapter never asks you to write a step.

Two things to know before you start. The dots `·` at the start of some lines **focus** on one case: inside a dotted block, Lean works on that case alone, and the theater shows only that case's goal. And when a step cannot close its case, Lean reports an error there, sets that case aside as unproved, and goes on to the next `·` block. Later frames show only the second case because of that focus, not because the first case was solved.

:::lab proof-theater model=00-the-claim-that-held/demos/ClampNoGuard caption="What you're looking at: Lean's own proof states for the claim about clamp, one step at a time; at the step omega cannot close, the theater shows its message in place."
Switch on Predict mode. Before each step, say how many goals Lean will show after it; a **goal** is what you must show, and each open case is one goal. Count only the goals of the case you are in. The last step of each case is `omega`, a step that settles arithmetic. Find the step where `omega` could not close its case, and read the message it prints there. At the step that fails, the theater keeps showing the case `omega` could not close, so count one goal there; the next step moves on to the second case. The final frame shows the last case, not the theorem: "no goals left" there means that case closed. The theorem as a whole is still unproved, because its first case failed.
:::

:::reveal a
The input to try is one with lo greater than hi: the generator never drew one. In the LAB, `omega` could not close the first case, and its message described inputs where lo is greater than x and also greater than hi. REASON reads that message line by line. One input that fits is lo = 10, hi = 5, x = 3. Lean evaluates `clamp 10 5 3` to {{fact 00-the-claim-that-held/demos/ClampTests#untested eval}}, above hi = 5: the check "`clamp 10 5 3` is at most 5" evaluates to {{fact 00-the-claim-that-held/demos/ClampTests#untestedHolds eval}}. A thousand tests passed, and the claim is false.
:::

:::reveal b
{{fact 00-the-claim-that-held/demos/ClampNoGuard#s2 goals_after}} cases: one where x < lo holds, one where it does not. A split never drops a case. A proof must cover every input, so each outcome of the test needs its own argument. The second if of `clamp` is split later, inside the second case.
:::

Here is the state right after the split, as Lean printed it. Each card is one goal, and its top line names its case: `isTrue` is the case where the test x < lo came out true, `isFalse` the case where it came out false. `¬` is read "not", so `¬x < lo` says that x is not below lo. In the theater you also met `h✝¹`: a second made-up name, so that two assumptions in one case do not clash.

:::state 00-the-claim-that-held/demos/ClampNoGuard@s2 after

## REASON

### What the tests never tried

If you chose a huge x or x equal to lo, you looked for the failure among inputs like the ones already tested. The tests themselves came from a **test generator**: a small program that makes test inputs. This one is pseudo-random, which means it follows a fixed sequence, so its counts come out the same on every run. And to make sensible ranges, it puts the smaller bound first. So every test had `lo ≤ hi`, read "lo is at most hi", and no test ever had the bounds the other way round.

:::preview the clamp tests in Lean
From `demos/ClampTests.lean`. The line of the generator that builds each input, smaller bound first (`min` takes the smaller of two numbers, `max` the larger):

```lean
    (min (small s1) (small s2), max (small s1) (small s2), small s3) :: randomInputs n s3
```

And three of the file's checks, each pinned by `#guard_msgs` like the hook in {{lesson 00-01}}:

```lean
/-- info: 1000 -/
#guard_msgs in
#eval tests.length

-- Every test passes: the result is never above `hi`.
/-- info: true -/
#guard_msgs in
#eval tests.all (fun (lo, hi, x) => clamp lo hi x ≤ hi)

-- Every test input has `lo ≤ hi`: the generator's assumption.
/-- info: true -/
#guard_msgs in
#eval tests.all (fun (lo, hi, _) => lo ≤ hi)
```
:::

The proof attempt does something different from the tests: it follows the code of `clamp` through every input at once, and gets stuck where it has nothing to stand on.

### Where omega got stuck

A **tactic** is a command that changes the proof state. This attempt uses three: `unfold` writes a definition out in full, `split` does a **case analysis** on an `if` (one case where its test is true, one where it is false), and `omega` settles arithmetic. You write them yourself later: `unfold` arrives in 07-01, `omega` in 07-05, `split` in chapter 09. The first step, `unfold clamp`, writes the definition of `clamp` into the claim:

:::state 00-the-claim-that-held/demos/ClampNoGuard@s1 after

The lines above `⊢` are the **context**, what you may assume. It holds two kinds of line. `lo hi x : Int` is a **variable** line: it says only that `lo`, `hi` and `x` are integers, any integers at all, as a mathematician writes "let lo, hi, x ∈ ℤ". The other kind is a **hypothesis**, an assumption about the variables; there is none yet. The line that starts with `⊢`, read "the goal is", holds the goal: the whole if, at most `hi`.

:::from-math
Written as a mathematician would, `clamp` is a piecewise function: clamp(lo, hi, x) is lo when x < lo; hi when x ≥ lo and x > hi; and x otherwise. `unfold` writes that definition into the goal, and `split` takes its cases one test at a time.
:::

`split` then splits on the first if, into the two cards you saw after commit b. In the case `isTrue`, the test x < lo came out true, and Lean recorded that as the hypothesis `h✝ : x < lo`. Lean made up the name `h✝`; the dagger `✝` means you cannot type it. In this case `clamp` returns `lo`, so "the result is at most hi" becomes "lo is at most hi". This is the card on which `omega` ran:

:::state 00-the-claim-that-held/demos/ClampNoGuard@s3 before

:::fold Write something before opening: what would you need to know to finish this case?
That lo is at most hi. Nothing above the line says so: the context says that lo, hi and x are integers and that x is below lo. Nothing stops lo from being larger than hi, and then the goal is false, so no step could finish this case. The other case is different. Its two sub-cases end in goals that follow from what is above the line, and `omega` closed both.
:::

:::tree 00-the-claim-that-held/demos/ClampNoGuard
The whole attempt, as a tree: each split makes two branches, the first case ends where `omega` failed, and the two sub-cases of the second end closed.
:::

### Reading the message

Here is everything the course's checker printed for this file. The last line, `as expected`, says that this demo file is meant to fail, and did.

:::read-the-error 00-the-claim-that-held/demos/ClampNoGuard
- **Where.** Lean underlines the `omega` in the first case, on line {{fact 00-the-claim-that-held/demos/ClampNoGuard first_error_line}}. `omega` is a tactic that settles many claims about integers built from sums, differences, comparisons, multiplication by fixed numbers, and division or remainder by a fixed number; it does not promise to settle every true one. Here the goal does not follow from the hypotheses, and omega could not close this case; Lean marks it and checks the others.
- **What each phrase says.** `could not prove the goal` means omega found no argument for this case's goal. `a possible counterexample may satisfy the constraints` means: here are conditions on the inputs, called **constraints**, that every input breaking the claim must satisfy, as far as omega worked it out. The constraint lines use letters, and the `where` block maps them back: `a := lo`, `b := x`, `c := hi`. So `a - b ≥ 1` says that lo − x is at least 1 (`≥` is read "is at least"): lo is greater than x. And `a - c ≥ 1` says that lo is greater than hi.
- **The real cause.** No hypothesis says lo ≤ hi. The tests never broke that condition, because their generator built it in: it put the smaller bound first, every time.
- **The fix.** State the condition. Add the hypothesis `h : lo ≤ hi` to the claim, so that the claim says what the tests assumed.
:::

:::figure I40 caption="What you're looking at: each point is a pair (lo, hi), with x not drawn; the tests drew only pairs with lo at most hi, and the failed proof points to the half where lo is greater than hi." misread="the tests were badly written"

The first line of the message, lo greater than x, picks the branch that returns lo. The second, lo greater than hi, picks the half of the plane where no test ever drew a point. In that half, an input with x at least lo still passes; only x below lo fails.

:::paper
Claim: for all integers lo, hi and x, clamp lo hi x ≤ hi. Case 1: x < lo. Then clamp returns lo, so we need lo ≤ hi; nothing gives it, and the argument stops here. Case 2: x ≥ lo. If hi < x, clamp returns hi, and hi ≤ hi. Otherwise it returns x, and x ≤ hi because hi < x is false. Case 2 is done; case 1 is stuck for want of lo ≤ hi.
:::

### From constraints to an input

The message describes inputs; it does not name one. So pick numbers that fit both lines. Start with lo, because both lines compare something with it: take lo = 10. The first line wants x below lo, so take x = 3. The second wants hi below lo, so take hi = 5.

Now **evaluate** `clamp` there, that is, compute its value. By hand first: x = 3 is below lo = 10, so `clamp` takes its first branch and returns lo, which is above hi = 5. Lean agrees: `clamp 10 5 3` evaluates to {{fact 00-the-claim-that-held/demos/ClampTests#untested eval}}, and "`clamp 10 5 3` is at most 5" evaluates to {{fact 00-the-claim-that-held/demos/ClampTests#untestedHolds eval}}. That input is a **counterexample**: one input on which the claim is false. Many others fit, since any lo works with any hi below it and any x below it. In the warm-up you pick your own.

### Add the assumption

The message pointed to the fix: put the condition into the statement. In `ClampGuarded.lean` the theorem has one more hypothesis, `h : lo ≤ hi`, and the same steps. Recall from {{lesson 00-01}}: a theorem is a statement with a proof Lean accepted. Here is the same first case:

:::state 00-the-claim-that-held/demos/ClampGuarded@s3 before

Now `h : lo ≤ hi` sits above the line, and the goal says exactly what `h` says. `omega` closes it, and the other cases close as before. The course's checker reports:

:::expected 00-the-claim-that-held/demos/ClampGuarded

`goal met: pass` means Lean accepted every step. `no sorry` means that no part of the proof was skipped with a placeholder. The `axioms` part lists the basic principles the proof relied on. The names are Lean's; you need not know them until 41-05, and {{lesson 00-04}} gives a first look.

:::from-math
The "basic principles" are what mathematicians call axioms: statements accepted without proof, on which every proof rests. Lean lists, for each theorem, exactly which ones its proof used.
:::

:::not-proved
`clamp_le_hi` in `ClampGuarded.lean` covers only inputs with lo ≤ hi. Callers can still pass lo greater than hi, and `clamp 10 5 3` still evaluates to {{fact 00-the-claim-that-held/demos/ClampTests#untested eval}}, above 5. It proves one property, "the result is at most hi"; any other, such as "the result is at least lo", would need its own theorem. It trusts the definition of `clamp` as written: if the code you ship differs, the theorem is about a different function. It says nothing about compiled code. The basic principles it relied on: {{fact 00-the-claim-that-held/demos/ClampGuarded axioms}}.
:::

:::deeper A failed proof is not always a false claim
Here an evaluation turned the message into a real counterexample. That is not always so. `omega` handles linear arithmetic over the integers and the natural numbers very well: sums, differences, comparisons, and multiplication or division by fixed numbers. Its own documentation says it is not yet a full decision procedure, so a failure means only that `omega` found no proof. Its constraints are a lead. Every counterexample satisfies them, so if no numbers fit, the claim is true. If numbers fit, evaluate the claim there, and only a failing evaluation settles it; for `clamp`, the evaluation of `clamp 10 5 3` is what settled it. A product of two unknowns is not linear; `omega` treats it as one new unknown number, and then the constraints can describe numbers that do not exist:

{{output 00-the-claim-that-held/demos/SquareOmega}}

The claim in `SquareOmega.lean` is that x ⋅ x is never below zero. The constraint asks for `a ≤ -1` with `a := x * x`: a square below zero. No integer fits: a negative number times itself is positive, so is a positive one, and zero times itself is zero. If no numbers fit, no counterexample exists: the claim is true and `omega` was too weak. The same file proves it with other steps.
:::

### The same shape in mathematics

:::two-handed code name="the clamp example"
`clamp lo hi x ≤ hi` failed with no hypothesis about the bounds, and Lean's message asked for lo greater than hi, with x below lo. With `h : lo ≤ hi`, the same steps closed every case. The tests never saw the difference, because their generator always produced lo ≤ hi.
:::

:::two-handed math name="the count example"
How many integers lie from m to n, both ends included? The usual answer is n − m + 1: from 3 to 7 there are {{fact 00-the-claim-that-held/demos/IntervalCount#forward eval}}. In `IntervalCount.lean` this is `count m n`, and the claim `count_pos` says it is always positive. After `unfold count` the goal is {{goals 00-the-claim-that-held/demos/IntervalCount@u1}}, and `omega` could not close it:

{{output 00-the-claim-that-held/demos/IntervalCount}}

There is one constraint this time. With `a := n` and `b := m`, `a - b ≤ -1` says that n − m is at most −1: n is below m. Evaluate one such input: `count 7 3` is {{fact 00-the-claim-that-held/demos/IntervalCount#backward eval}}. No integer lies from 7 up to 3, so the true count is 0, and the formula gives a negative number instead.
:::

With the hypothesis `h : m ≤ n`, the theorem `count_pos_of_le` takes the same two steps. Here is its state after `unfold count`; the only error in the file is the one on line {{fact 00-the-claim-that-held/demos/IntervalCount first_error_line}}, in `count_pos`.

:::state 00-the-claim-that-held/demos/IntervalCount@g1 after

A textbook rarely writes "m ≤ n" beside n − m + 1; the reader supplies it. Lean supplies nothing: a condition is in the statement, or Lean does not assume it. The clamp example and the count example fail, and are fixed, in the same way.

:::from-code
The hypothesis `h : lo ≤ hi` is a precondition, like an assertion at the top of the function or a `requires` clause in a contract. Unlike an assertion, it checks nothing at run time: the theorem says nothing about calls that break it, and `clamp` still accepts them. A test generator that builds a precondition into its inputs never tests what happens when the precondition is broken. Filtering random inputs to "valid" ones has the same effect. Ask of every generator: which inputs can it never produce?
:::

:::from-math
The number of integers in the interval from m to n is n − m + 1 when m ≤ n; when m > n the interval is empty, and the count is 0, which the formula gives only at m = n + 1. Textbook statements often leave a hypothesis like m ≤ n to context. In Lean there is no context beyond the statement, so a missing hypothesis shows up as a stuck goal. Here the stuck goal was exactly the hypothesis the statement left out.
:::

## IN YOUR EDITOR

Once your workbench is set up ({{lesson 00-05}}), open `chapters/00-the-claim-that-held/demos/ClampNoGuard.lean` and put the cursor at the end of the first `split` line, line {{fact 00-the-claim-that-held/demos/ClampNoGuard#s2 line}}. The Infoview, the editor's panel for proof states, shows:

:::state 00-the-claim-that-held/demos/ClampNoGuard@s2 after

The red underline sits on line {{fact 00-the-claim-that-held/demos/ClampNoGuard first_error_line}}, under `omega`. To check the file, run this from the repository root:

```sh
./prove check chapters/00-the-claim-that-held/demos/ClampNoGuard.lean
```

You should see:

:::expected 00-the-claim-that-held/demos/ClampNoGuard

`as expected` means this course file is meant to fail, and it failed the way it should. Until your workbench is ready, the same file runs in your browser: {{live 00-the-claim-that-held/demos/ClampNoGuard}}

## PRACTICE

**Warm-up** (`00-02-ex1`, about five minutes): choose numbers for `lo`, `hi` and `x` that fit both lines of Lean's message, so that `clamp` returns a value above `hi`. Use an input of your own, not the lesson's 10, 5 and 3; try one with x = 0. Write numbers from 0 up: negative numbers in your files come in a later lesson, so the check refuses `-1` here, although `Int` itself has negatives. You write values, not proofs. Checking with `./prove` needs the workbench from {{lesson 00-05}}; until then, the browser version is the way in: {{live 00-the-claim-that-held/exercises/02-ex1-an-input-nobody-tested/UntestedInput}}

:::exercises

## EXPLAIN IT

Answer the three EXPLAIN IT prompts about `clamp`, in a few sentences each, under 00-02 in your notes, in the order of the prompts. Until your workbench is set up ({{lesson 00-05}}), a text file of your own works as well.

Then open "Check your explanation" below; it is also "00-02 check your explanation" in `chapters/00-the-claim-that-held/HINTS.md`.

## CARDS

```card
id: 00-02-a
q: A proof attempt fails, and Lean's message lists conditions on the inputs. What do they describe, and what do you do next?
a: Conditions that every input breaking the claim must meet, as far as the step worked them out. Pick numbers that fit them and evaluate the claim there; only a failing evaluation settles it.
```

```card
id: 00-02-b
q: clamp passed every random test, and every branch ran. Why did the tests miss the failure?
a: The generator always put the smaller bound first, so no test had lo greater than hi, and every failing input has lo greater than hi.
```
