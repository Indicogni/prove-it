<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions

Option: (a) primes that leave remainder 3, or (b) a bounded monotone sequence converges. Delete the one you did not take.

Every formal statement rests on choices made before any proof: which form states the result, how a remainder is written, which number the construction builds. Name each choice, give the reason, and give one alternative you did not take. Then say, as precisely as you can, what your theorems do **not** say. The `RUBRIC.md` skills this file shows: **abstraction**, **adversarial-inputs**, and part of **evidence**.

## Modelling choices

| Choice | Why | An alternative, and what it would change |
|---|---|---|
| "Leaves remainder 3" is `p % 4 = 3` | | |
| "Infinitely many" is stated twice: `∀ n, ∃ p, n < p ∧ …` and `{p \| …}.Infinite` | | |
| The construction is `4 * n.factorial - 1` | | |
| (b) The limit is `sSup (Set.range a)`, not `⨆ n, a n` | | |
| (b) "Never goes down" is `Monotone a`, not `StrictMono a` or `∀ n, a n ≤ a (n + 1)` | | |
| (b) Node 2 has no bound among its hypotheses | | |
| The blueprint has these nodes | | |
| The contract holds (or leaves out) the nodes | | |
| … | | |

## Edge cases

For each input where something could go wrong, write what your statement says there and whether that is what you meant (lesson 12-03). Places to look in (a): `n = 0`, where `n!` is 1; the subtraction `4 * n! - 1`, which stops at zero for an argument below 1; `m = 3`, where node 3's prime is `m` itself; the prime 2 and node 1. In (b): a constant sequence; a sequence with no bound, where `sSup` is 0; `ε` very large; a sequence that reaches its bound at some index.

| Input | What the statement says there | Meant? |
|---|---|---|
| | | |

## Not proved

What your theorems leave open. Be specific: name the property, and say why it matters or why it does not. Some places to look in (a): how many such primes there are below a bound; whether the prime the proof finds is the smallest above `n`; primes that leave remainder 1; other moduli. In (b): how fast the sequence converges (the proof gives an `N` but no bound on it); sequences that never go up; sequences in other spaces than `ℝ`; whether a convergent sequence must be bounded. In both: what the kernel, the imports and `./prove` are trusted for.

-
-
-
