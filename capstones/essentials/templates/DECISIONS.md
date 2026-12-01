<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions

Option: (a) the sort / (b) the sums.

Every formal statement rests on choices that were made before any proof: which type holds the numbers, how a definition is written, what a closed form means at the edges. Name each choice, give the reason, and give one alternative you did not take. Then say, as precisely as you can, what your theorems do **not** say. The `RUBRIC.md` skills this file shows: **abstraction**, **adversarial-inputs**, and part of **evidence**.

## Modelling choices

| Choice | Why | An alternative, and what it would change |
|---|---|---|
| The numbers are `Nat` | | |
| (a) `Sorted` is three rules / (b) each sum is a recursive function | | |
| (a) "same elements" is `List.Perm` / (b) each closed form is multiplied out to avoid `/` | | |
| … | | |

## Edge cases

For each input where something could go wrong (the empty list, a list with repeated elements, `n = 0`, a subtraction that stops at zero, a division), write what your statement says there and whether that is what you meant (lesson 12-03).

| Input | What the statement says there | Meant? |
|---|---|---|
| | | |

## Not proved

What your theorems leave open. Be specific: name the property, and say why it matters or why it does not. Some places to look: how fast the function runs; whether a compiled program behaves like the Lean definition; numbers that do not fit in a machine word; what the function does on inputs your statements do not mention; anything the kernel and `./prove` are trusted for.

-
-
-
