---
chapter: 00
title: The claim that held for forty cases
part: "0"
branch: spine
package: core
skills: [evidence, adversarial-inputs]
gate: false
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 00 · The claim that held for forty cases

Lean is a programming language and a proof checker in one: it can compute a value, and it can check a proof that a claim holds for every input. This chapter shows both, and the difference.

Here is a claim: for every natural number n (0, 1, 2, …), the number n² + n + 41 is prime. Try n = 0, 1, 2, 3 and you get 41, 43, 47, 53, all prime. Lean evaluates the first forty inputs in one line, then the next one:

```lean
/-- info: true -/
#guard_msgs in
#eval (List.range 40).all (fun n => isPrime (n * n + n + 41))

/-- info: false -/
#guard_msgs in
#eval isPrime (40 * 40 + 40 + 41)
```

The comment above each `#eval` is what Lean printed; `#guard_msgs` fails the course's build if that ever changes. `isPrime` is a short function in `demos/EulerHook.lean`.

Code has the same trap. `clamp lo hi x` forces `x` into the range from `lo` to `hi`, and passes a thousand random tests that run every branch. A proof that its result is never above `hi` fails, and Lean's message describes inputs that no test produced; lesson 00-02 finds them.

A test checks the inputs it tries; a proof covers every input its statement allows. In this chapter you read a real proof step by step and learn what "Lean accepted it" does and does not mean. You write no Lean yet.

## Before you start

**Assumed knowledge:** school algebra. The course as a whole assumes some programming or some proof-based mathematics, but chapter 00 needs neither, and it explains every term it uses.

**Time:** about {{time 00 code}} on the Code lens, {{time 00 math}} on the Math lens and {{time 00 both}} on Both, generated from the lessons' estimates.

**Setup:** lessons 00-01 to 00-04 run in your browser. Lesson 00-05 sets up your workbench: Codespaces, the dev container or a local install (`START.md`).

## Who finds this chapter hard, and why

- **Software engineers:** a green suite with full branch coverage feels like evidence about every input; here it misses the input that breaks the claim.
- **Mathematicians:** you know forty cases prove nothing; what is new is telling a computation Lean ran apart from a proof it checked.
- **Students and self-learners:** six symbols arrive in 00-03, read aloud with a card beside you; the setup in 00-05 is the hardest step, and everything before it needs only a browser.
- **Main misconception:** "a test suite that passes is almost a proof" (M2).

## Lessons

[E] marks the Essentials lessons. All five are on the Essentials path.

| ID | Lesson | What it covers |
|---|---|---|
| 00-01 [E] | Forty tests and a counterexample | what one evaluation settles; where Euler's polynomial fails, and why; tests sample, proofs cover |
| 00-02 [E] | A failed proof names the input nobody tested | Lean's message about `clamp` as a map of untested inputs; the assumption the tests made silently; failed is not always false |
| 00-03 [E] | Your first proof, step by step | goals, hypotheses and proof states; a three-step proof read aloud; six symbols |
| 00-04 [E] | Who checks the checker | statement versus proof; the small checker and its untrusted helpers; what a `sorry` warning means |
| 00-05 [E] | Your workbench and how this course works | setup, `./prove doctor` and the Infoview; the lesson loop, hints and calibration; versions, AI rules, privacy |

Also here: the AI item `00-ai1`, an assistant's claim to judge. No gate, no review; predictions here never count toward calibration.

## Run it

Once your workbench is set up (00-05):

```sh
./prove doctor
./prove check 00-01-ex1
./prove check 00-ai1
```

## Skills

`evidence` (what a test, a check or a proof covers) and `adversarial-inputs` (the input that breaks a claim).

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/00-the-claim-that-held/
- `CONCEPTS.md` (recap), `HINTS.md` (hints), `PREDICT.md` (predictions); `./prove notes 00` writes `NOTES.md`.
- Solutions: `solutions/chapters/00-the-claim-that-held/`.
