---
chapter: 33
title: Number theory
part: ""
branch: math
package: math
skills: [search, intent]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 33 · Number theory

Multiply the first six primes and add one:

```lean
/-- info: 30031 -/
#guard_msgs in
#eval 2 * 3 * 5 * 7 * 11 * 13 + 1
```

None of the six primes divides 30031. Is it prime? Its smallest factor above one:

```lean
/-- info: 59 -/
#guard_msgs in
#eval Nat.minFac 30031
```

So 30031 = 59 · 509. Euclid never claimed that the product plus one is prime. Two claims, as Lean statements. Read `Nat.Prime p` as "p is prime", `∀ p ∈ ps` as "for every `p` in the list `ps`", `ps.prod` as the product of the list, and `q ∉ ps` as "`q` is not in `ps`":

```lean
/-- A careless reading: multiply any list of primes, add one, and the result is prime. -/
def ProductPlusOneIsPrime : Prop :=
  ∀ ps : List ℕ, (∀ p ∈ ps, Nat.Prime p) → Nat.Prime (ps.prod + 1)
```

```lean
/-- Euclid's claim, in his own form: every list of primes leaves out some prime. Lesson 33-03
proves it. -/
def EuclidsClaim : Prop :=
  ∀ ps : List ℕ, (∀ p ∈ ps, Nat.Prime p) → ∃ q, Nat.Prime q ∧ q ∉ ps
```

The six primes refute the first (`demos/Hook30031.lean`). The second is Euclid's theorem. When you state a result, which does your statement say? This chapter proves Euclid's theorem in your own words, and reuses 30031 as a toy RSA modulus.

## Before you start

**Assumed knowledge:** chapters 30 to 32; from the spine, `∣` (03-04), `∃` (06-03, 06-04), `omega` (07-05) and `decide` (10-02); school arithmetic. Gcd, Bézout's identity, congruences and Fermat's little theorem start here from their definitions.

**Time:** about {{time 33 code}} on the Code lens, {{time 33 math}} on the Math lens and {{time 33 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** `a ∣ b` is a statement with a witness inside, not a test; `ZMod 4` is a type, not `%`.
- **Mathematicians:** Lean refuses Euclid's algorithm until you say why it stops, and Fermat's lemma asks for an instance saying 59 is prime.
- **Students and self-learners:** the step from "it works on these examples" to "it holds for every number".
- **Main misconception (M1):** a statement that Lean accepts is the claim you meant.

## Lessons

Each lesson has a Warm-up, a Core exercise and a read-the-proof-state item; 33-05 adds the Stretch.

| ID | Lesson | What it covers |
|---|---|---|
| 33-01 | Divisibility is an existential | `a ∣ b` is an `∃`; `/` is not `∣`; `split`; `plausible` tests before you prove |
| 33-02 | gcd and Bézout | Euclid's algorithm and its measure; `#eval` against `decide`; Bézout's identity; `set` |
| 33-03 | Euclid's theorem in your own words | which statement says "infinitely many primes"; a proof under imports that leave Mathlib's theorem out |
| 33-04 | Modular arithmetic | `%` against `ZMod n`; every `n` as finitely many remainders (`interval_cases`) |
| 33-05 | Fermat's little theorem and a toy RSA | Fermat's lemma and its `Fact` instance; the toy key, tested, then proved |

Also here: `33-mx` (a divisibility read in ℤ), the review (`33-review`), two AI items (`33-ai1`, `33-ai2`), and Gate 33 with its twin and its paper item. Checkpoint CP3-M follows this chapter.

## Run it

```sh
./prove check 33-01
./prove check --gate 33
```

Both need the math package (`cd math && lake exe cache get`, lesson 30-01).

## Skills

`search` and `intent`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/33-number-theory/; `CONCEPTS.md`, `HINTS.md`, `PREDICT.md`; solutions in `math/solutions/chapters/33-number-theory/`.
- Further reading: Euclid, *Elements*, IX.20 ([Joyce's edition](https://mathcs.clarku.edu/~djoyce/elements/bookIX/propIX20.html)); Hardy and Wright, *An Introduction to the Theory of Numbers*, chapters 1, 2 and 6; Rivest, Shamir and Adleman, *CACM* 21(2), 1978.
