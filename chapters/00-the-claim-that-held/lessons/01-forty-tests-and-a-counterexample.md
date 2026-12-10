---
id: 00-01
title: Forty tests and a counterexample
minutes: 27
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
lab: none
figures: [I1]
recall: []
skills: [evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

This is the first lesson, so there is nothing to recall yet. From the next lesson on, each lesson opens with up to three short review cards from earlier lessons. You can always skip them. Everything in chapter 00 runs in your browser; you install nothing until {{lesson 00-05}}.

How each lesson runs, in three lines:

- **The loop.** Recall old cards; predict an answer and say how sure you are; see Lean's real output; read why it came out that way; practise.
- **The lens switch.** Code, Math or Both, at the top of every page: it puts code or mathematics examples first and opens the matching side notes. It never hides text the lesson needs.
- **The details** (hints, the review schedule, what "how sure you are" is for) are in {{lesson 00-05}}.

## COMMIT

Here is a claim about numbers. A **claim** is an everyday sentence that is either true or false. This one says: for every **natural number** n (0, 1, 2, and so on), the number n² + n + 41 is prime. A natural number is **prime** when it is at least 2 and no natural number other than 1 and itself divides it: 7 is prime, 15 is not, because 3 divides it.

Work out the first few values yourself:

- n = 0: 0 + 0 + 41 = 41
- n = 1: 1 + 1 + 41 = 43
- n = 2: 4 + 2 + 41 = 47
- n = 3: 9 + 3 + 41 = 53

All four are prime. The polynomial n² + n + 41 is a classic, and this chapter calls it Euler's polynomial.

To check more inputs, this course uses **Lean**. Lean is a programming language and a proof checker in one. You can ask it to compute a value, as any programming language does, or to check a proof that a claim holds for every input. Mathematicians use it to check results, and engineers use it to check code. This chapter shows both uses, and the difference between them.

To **evaluate** a formula at an input is to put a number in for n and compute the result. The number you put in is the **input**; the result is the **value**. Lean evaluated n² + n + 41 at all forty inputs from 0 to 39 and asked of each value "is this prime?" Its answer for the whole list was {{fact 00-the-claim-that-held/examples/Euler#first40 eval}}: yes, for every one of the forty.

```commit
id: a
kind: choice
prompt: Lean evaluated n² + n + 41 at every n from 0 to 39, and each value was prime. Which statement does that evidence support?
choice: y | It is prime for each n from 0 to 39; about other inputs it says nothing yet. | correct
choice: x | n² + n + 41 is prime for every natural number n. | misc=M2
choice: z | It is prime for every n, because the values grow by 2, 4, 6, 8, … and that pattern keeps going. | misc=pattern-proves
choice: w | Nothing: examples are not evidence once a claim is about infinitely many numbers. | misc=tests-worthless
feedback: x | Forty inputs are forty inputs. The claim talks about every natural number, and there are infinitely many; forty evaluations settle forty of them and leave all the others open, however many passed.
feedback: y | Right. Each evaluation settles its own input and says nothing about any other input. Forty of them settle forty inputs.
feedback: z | The gaps really do grow by 2, 4, 6, 8 for as long as you care to look, and the claim still fails, as the reveal shows. A pattern in the values you have seen describes those values. It is not a reason the next value must be prime.
feedback: w | Examples are real evidence: each evaluation settles its input, and one evaluation that fails would refute the claim on its own. What forty passing evaluations cannot do is settle the inputs nobody tried.
```

```commit
id: b
kind: choice
prompt: At n = 41, is n² + n + 41 prime?
choice: y | Probably: after a long run of primes, the next value is very likely prime too. | misc=pattern-proves
choice: x | No: each part of the sum is a multiple of 41, so the value is 41 times a number bigger than 1. | correct
choice: z | You cannot tell without evaluating it: whether a number is prime depends on all its divisors. | misc=must-evaluate
feedback: x | Right. 41·41 + 41 + 41 = 41·(41 + 1 + 1) = 41·43, and the LAB shows Lean agrees.
feedback: y | A run of primes says nothing about the next value. Here every part of the sum is a multiple of 41, whatever came before, so the value is a multiple of 41 that is bigger than 41.
feedback: z | Here you can tell without evaluating anything. Pull 41 out of each part of the sum and the value is 41 times a number bigger than 1. An argument about the shape of the formula settles the input on its own.
```

## LAB

Try it yourself, with nothing installed. This link opens the course's file `examples/Euler.lean` in the Lean playground, a web page that runs Lean:

{{live 00-the-claim-that-held/examples/Euler}}

In the file, `euler n` computes n² + n + 41, and `isPrime` answers `true` or `false`. Each line that starts with `#eval` asks Lean to evaluate one thing, and Lean prints the value beside it. Find the line `#eval isPrime (euler 40)`. Read its answer, then change 40 to 39, then to 41, and read the answer each time. The note next to the link is a caveat: the playground runs its own Lean version, which can differ from the course's, so the answers this page quotes, which come from the course's version, are the ones to trust.

If you stay on this page, here are the values Lean computed at the edge of the forty:

| n | value of n² + n + 41 | prime? |
|---|---|---|
| 39 | {{fact 00-the-claim-that-held/examples/Euler#at39 eval}} | {{fact 00-the-claim-that-held/examples/Euler#prime39 eval}} |
| 40 | {{fact 00-the-claim-that-held/examples/Euler#at40 eval}} | {{fact 00-the-claim-that-held/examples/Euler#prime40 eval}} |
| 41 | {{fact 00-the-claim-that-held/examples/Euler#at41 eval}} | {{fact 00-the-claim-that-held/examples/Euler#prime41 eval}} |

For comparison, Lean also evaluated 41·41 = {{fact 00-the-claim-that-held/examples/Euler#square41 eval}} and 41·43 = {{fact 00-the-claim-that-held/examples/Euler#product4143 eval}}. All forty values from n = 0 to 39, in order: {{fact 00-the-claim-that-held/examples/Euler#values eval}}.

:::preview the hook in Lean
This is the fragment the chapter opens with, from `demos/EulerHook.lean`:

```lean
/-- info: true -/
#guard_msgs in
#eval (List.range 40).all (fun n => isPrime (n * n + n + 41))

/-- info: false -/
#guard_msgs in
#eval isPrime (40 * 40 + 40 + 41)
```

Read it aloud. `List.range 40` is the list of inputs 0 to 39. `.all` asks "is this true for every one of them?" `fun n => …` means "for each n, compute …". The comment above each `#eval` line is what Lean printed, and `#guard_msgs` makes the course's build fail if Lean ever prints something else. You do not need to write any of this yet; chapter 01 teaches it.
:::

:::reveal a
"It is prime for each n from 0 to 39; about other inputs it says nothing yet" is the statement the evidence supports. The very next input breaks the claim: at n = 40, Lean's answer to "is it prime?" is {{fact 00-the-claim-that-held/examples/Euler#prime40 eval}}, and the value is 41·41 = {{fact 00-the-claim-that-held/examples/Euler#square41 eval}}. Nothing in the forty passing evaluations warned of it. Each of them settled its own input, and n = 40 was not among them.
:::

:::reveal b
Not prime. Pull 41 out of each part of the sum: 41·41 + 41 + 41 = 41·(41 + 1 + 1) = 41·43. Lean agrees: the value at n = 41 is {{fact 00-the-claim-that-held/examples/Euler#at41 eval}}, the same as 41·43, and its answer to "is it prime?" is {{fact 00-the-claim-that-held/examples/Euler#prime41 eval}}. You knew that before Lean said it, from the shape of the sum.
:::

## REASON

The course keeps a register of common misconceptions, and the M2 callout quotes it.

:::misconception M2 src=chapters/00-the-claim-that-held/examples/Euler.lean
Forty passing evaluations felt like most of a proof, and they were not even close: they covered forty inputs out of infinitely many. A passing test settles the input it ran and no other. The rest of this course is about the step that does cover every input.
:::

### What an evaluation tells you

If you picked "n² + n + 41 is prime for every natural number n", you read forty passing evaluations as evidence about every input. Many careful people read them that way. It feels reasonable: forty successes in a row, no failure, so the pattern must be real.

Look at what each evaluation did. It took one input, computed one value, and tested that value for being prime. A **test** is exactly this: evaluate the code on inputs you chose, and compare the result with what you expected. A test is good evidence, about its own input. The evaluation at n = 7 settles n = 7, as far as `isPrime` really means prime ({{lesson 00-04}} says more about that), and tells you nothing about n = 8.

:::lean src=chapters/00-the-claim-that-held/examples/Euler.lean
`#eval` runs the code on the inputs written in it and prints the value. It says nothing about any input it was not given.
:::

So the forty evaluations settle forty inputs. The claim talks about all natural numbers. The difference between those two is where n = 40 was waiting.

### Why 40, and why 41 too

You do not need a computer to see why n = 40 fails. The question to ask of a formula like this one is: is there an input that makes every term share a factor? Rewrite the polynomial: n² + n is n·(n + 1), so

n² + n + 41 = n·(n + 1) + 41.

At n = 40 the product is 40·41, and 40·41 + 41 = 41·(40 + 1) = 41·41. Every term is a multiple of 41, so the value is too, and it is not prime.

At n = 41 the product is 41·42, and 41·42 + 41 = 41·43. The same idea works: as soon as 41 divides n or n + 1, it divides n·(n + 1), so it divides the value. And once n is at least 1, the value is bigger than 41, so 41 is a divisor other than 1 and the value itself.

:::fold Write something before opening: without evaluating anything, which other inputs below 100 must give a multiple of 41 that is not prime?
81 and 82. The argument needs 41 to divide n or n + 1. Below 100 that means n = 40 or 81 (one less than a multiple of 41) and n = 41 or 82 (a multiple of 41). The input n = 0 is a multiple of 41 too, but its value is 41 itself, which is prime: there the other factor is 1.

Lean's values agree with the argument:

| n | n + 1 | 41 divides | value at n | the same number as |
|---|---|---|---|---|
| 40 | 41 | n + 1 | {{fact 00-the-claim-that-held/examples/Euler#at40 eval}} | 41·41 = {{fact 00-the-claim-that-held/examples/Euler#square41 eval}} |
| 41 | 42 | n | {{fact 00-the-claim-that-held/examples/Euler#at41 eval}} | 41·43 = {{fact 00-the-claim-that-held/examples/Euler#product4143 eval}} |
| 81 | 82 | n + 1 | {{fact 00-the-claim-that-held/examples/Euler#at81 eval}} | 41·163 = {{fact 00-the-claim-that-held/examples/Euler#product41163 eval}} |
| 82 | 83 | n | {{fact 00-the-claim-that-held/examples/Euler#at82 eval}} | 41·167 = {{fact 00-the-claim-that-held/examples/Euler#product41167 eval}} |

Lean's list of every input below 100 where the value is not prime is {{fact 00-the-claim-that-held/examples/Euler#fails100 eval}}. It contains 40, 41, 81 and 82. The other inputs in that list fail for other reasons, with other factors: at n = 44 the value is {{fact 00-the-claim-that-held/examples/Euler#at44 eval}}, the same number as 43·47 = {{fact 00-the-claim-that-held/examples/Euler#product4347 eval}}. Now that you have the answer, check 81 and 82 yourself in the playground link of the LAB.
:::

Notice what happened there. Nobody evaluated n = 81 before the argument said it fails. The argument is about the shape of the formula, n·(n + 1) + 41, not about any one value, so it settles inputs that nobody ran.

### Tests sample, proofs cover

The argument about 41 is small, but it is the seed of everything in this course. Written out so that every step can be checked, an argument like it is a **proof**. Lean can check proofs as well as evaluate code, and {{lesson 00-03}} steps through one, line by line.

Three words carry the rest of the course, so here they are once, side by side:

- A **claim** is an everyday sentence that is true or false: "n² + n + 41 is prime for every natural number n".
- A **statement** is a claim written exactly, in Lean. It says which inputs it talks about: it draws a fence around them.
- A **theorem** is a statement with a proof that Lean accepted.

A proof does not try inputs one at a time. It covers every input its statement allows, the whole fence at once. The fence is drawn by what the statement says, not by what the writer had in mind. If the statement leaves an input out, the proof says nothing about it. {{lesson 00-04}} returns to this.

:::figure I1 caption="What you're looking at: a test marks the inputs it tried; a proof covers every input inside the fence its statement draws, and nothing outside it." misread="a proof covers every input you had in mind, whatever its statement says"

Read the figure from the top. The row of boxes is every input there is, and it goes on past the edge. In the top panel, each dot is one evaluation that passed; the dashed box with a cross is the input where the claim fails; every other box is untouched, whatever the dots next to it say. The bottom panel shows a proof of a smaller statement: "for every natural number n below 40, n² + n + 41 is prime". Its fence holds the inputs 0 to 39, and the proof covers all of them at once, whether anyone tried them or not. The crossed input, 40, and every input after it sit outside the fence, and about them this statement says nothing.

:::from-code
Teams pay for proofs where a small component decides a lot, and tests and proofs work together there. Cedar, the AWS language for authorization policies, is one example: AWS writes executable Lean models of Cedar's components, proves properties about them, and checks the Rust implementation against them with differential random testing. The proofs cover every input of the model; the random tests check, on the inputs they draw, that the shipped code agrees with it. {{lesson 25-05}}, on the software path, builds the same loop at small scale, and the `policy-engine` capstone has you prove properties of a small authorization language.
:::

### The same trap in code

:::two-handed math name="the Euler example"
The claim: n² + n + 41 is prime for every natural number n. Lean evaluated forty inputs, 0 to 39, and every value was prime. The claim still fails at n = 40, where the value is 41·41. An argument about the shape of the formula finds that failure, and the ones at 41, 81 and 82, without evaluating anything.
:::

:::two-handed code name="the clamp tests"
`clamp lo hi x` forces a value `x` into the range from `lo` to `hi`. A thousand random tests of "the result is never above `hi`" passed, and every branch of the code ran; {{lesson 00-02}} asks whether that settles the claim.
:::

### Honest about tests

None of this makes tests worthless. If you picked "nothing: examples are not evidence", look again at n = 40: one evaluation refuted a claim about infinitely many numbers. Tests are cheap to write and fast to run, and they find failures quickly. A **counterexample** is an input where a claim fails, and one counterexample is enough to refute a claim. This course uses tests to hunt for counterexamples and proofs to cover every input a statement allows.

:::from-code
Property-based testing tools such as QuickCheck and Hypothesis draw random inputs from a generator and check a property on each. Their results are only as wide as the generator. Branch coverage counts which branches ran, not which inputs reached them; {{lesson 00-02}} shows a function with full branch coverage and a whole kind of input that never arrived.
:::

:::from-math
The argument about 41 generalizes: no polynomial with integer coefficients, other than a constant, gives a prime at every natural number.
:::

## IN YOUR EDITOR

Once your workbench is set up ({{lesson 00-05}}), you can run the same file on your own machine. Open `chapters/00-the-claim-that-held/examples/Euler.lean` and put the cursor at the end of the line `#eval isPrime (euler 40)` (line {{fact 00-the-claim-that-held/examples/Euler#prime40 line}}). The Infoview, the panel beside the file in your editor ({{lesson 00-05}} sets it up), shows Lean's answer: {{fact 00-the-claim-that-held/examples/Euler#prime40 eval}}.

From the repository root (the course's top folder, the one that holds `START.md`; {{lesson 00-05}} explains), run:

```sh
./prove check chapters/00-the-claim-that-held/examples/Euler.lean
```

You should see:

:::expected 00-the-claim-that-held/examples/Euler

"goal met: pass" means Lean read the whole file with no error and nothing left unfinished. In the brackets, "no sorry" means no step was skipped with a placeholder ({{lesson 00-04}} shows one). For a file that holds a proof, the brackets also list the basic principles the proof relied on. This file has no proof, so no such list appears; {{lesson 00-02}} shows one, and {{lesson 00-04}} says more. Until your workbench is ready, the playground link in the LAB does the same job.

## PRACTICE

**Warm-up** (`00-01-ex1`, about 5 minutes): the polynomial 2n² + 29 also starts with a long run of primes. Find the first input where its value is not prime. Predict it with this lesson's question first (which input makes every term share a factor?), then confirm it by evaluation. The argument gives a failing input; to know it is the first, every smaller input must give a prime. You write one number, not a proof.

The card below opens the exercise in your browser, with nothing to install. The `./prove check` line works once your workbench is set up in {{lesson 00-05}}.

:::exercises

## EXPLAIN IT

Writing an idea in your own words is how you find out whether you have it. Answer the three EXPLAIN IT prompts about `isPrime` and `secondPoly` from the warm-up, under 00-01 in your notes, in the order of the prompts. Until your workbench is set up ({{lesson 00-05}}), a text file of your own works as well.

The first prompt asks what the code computes, so here is the code, from the warm-up's file `FirstFailure.lean`, with a plain reading of each piece. The same `isPrime` is in this lesson's `examples/Euler.lean`.

:::preview the code of isPrime and secondPoly, piece by piece
```lean
def isPrime (n : Nat) : Bool :=
  2 ≤ n && ((List.range n).drop 2).all (fun d => n % d != 0)
```

```lean
def secondPoly (n : Nat) : Nat := 2 * n * n + 29
```

Read it a piece at a time:

| Piece | Read it as |
|---|---|
| `def isPrime (n : Nat) : Bool :=` | "`isPrime` is a function. It takes a natural number `n` (0, 1, 2, …) and answers `true` or `false` (a `Bool`). Its answer is:" |
| `2 ≤ n && …` | "`n` is at least 2, and …". `&&` is read "and": the answer is `true` only when both sides are. |
| `List.range n` | the list of the numbers 0, 1, …, up to `n − 1` |
| `.drop 2` | the same list with its first two numbers, 0 and 1, dropped: 2, 3, …, `n − 1`. These are the candidate divisors. |
| `.all (fun d => …)` | "for every number `d` in that list, …": `true` when the condition holds for each one |
| `n % d != 0` | "the remainder of `n` divided by `d` is not 0", that is, "`d` does not divide `n`". `%` is the remainder, `!=` is read "is not equal to". |
| `def secondPoly (n : Nat) : Nat := 2 * n * n + 29` | "`secondPoly n` is 2 · n · n + 29", the polynomial 2n² + 29. `*` is multiplication. |

All together: `isPrime n` is `true` exactly when `n` is at least 2 and no number from 2 up to `n − 1` divides it, which is the school definition of a prime. It finds out by trying every candidate in turn, which is why its comment warns that it is slow for large `n`. For `n` = 0 or 1 the first test, `2 ≤ n`, already fails, so the answer is `false`. You do not write code like this yet; chapter 01 teaches each piece.
:::

Then open "Check your explanation" below; it is also "00-01 check your explanation" in `chapters/00-the-claim-that-held/HINTS.md`.

## CARDS

```card
id: 00-01-a
q: Lean evaluated n² + n + 41 at every n from 0 to 39 and got forty primes. What does that tell you about n = 40?
a: Nothing. An evaluation covers only the inputs it is given; at n = 40 the value is 41 · 41.
```

```card
id: 00-01-b
q: Without a calculator, why is 40² + 40 + 41 not prime?
a: It is 40 · 41 + 41 = 41 · 41.
```
