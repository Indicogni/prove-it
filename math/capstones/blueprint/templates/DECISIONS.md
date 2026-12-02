<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions

Option: (a) primes that leave remainder 3.

Every formal statement rests on choices made before any proof: which form states the result, how a remainder is written, which number the construction builds. Name each choice, give the reason, and give one alternative you did not take. Then say, as precisely as you can, what your theorems do **not** say. The `RUBRIC.md` skills this file shows: **abstraction**, **adversarial-inputs**, and part of **evidence**.

## Modelling choices

| Choice | Why | An alternative, and what it would change |
|---|---|---|
| "Leaves remainder 3" is `p % 4 = 3` | | |
| "Infinitely many" is stated twice: `∀ n, ∃ p, n < p ∧ …` and `{p \| …}.Infinite` | | |
| The construction is `4 * n.factorial - 1` | | |
| The blueprint has these nodes | | |
| The contract holds (or leaves out) the nodes | | |
| … | | |

## Edge cases

For each input where something could go wrong, write what your statement says there and whether that is what you meant (lesson 12-03). Places to look: `n = 0`, where `n!` is 1; the subtraction `4 * n! - 1`, which stops at zero for an argument below 1; `m = 3`, where node 3's prime is `m` itself; the prime 2 and node 1.

| Input | What the statement says there | Meant? |
|---|---|---|
| | | |

## Not proved

What your theorems leave open. Be specific: name the property, and say why it matters or why it does not. Some places to look: how many such primes there are below a bound; whether the prime the proof finds is the smallest above `n`; primes that leave remainder 1; other moduli; what the kernel, the imports and `./prove` are trusted for.

-
-
-
