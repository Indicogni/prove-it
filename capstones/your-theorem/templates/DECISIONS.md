<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions: the capstone sections

Your folder already has a `DECISIONS.md`: the template copied it, and milestones 5 and 7 wrote entries in it. **Do not copy this file over it.** Keep your entries, and add the three sections below at its end.

Every formal statement rests on choices made before any proof: which type stands for a quantity, which definition stands for an idea, which hypotheses a statement carries. Name each choice, give the reason, and give one alternative you did not take. Then say, as precisely as you can, what your theorems do **not** say. The `RUBRIC.md` skills these sections show: **abstraction**, **adversarial-inputs**, and part of **evidence**.

## Modelling choices

| Choice | Why | An alternative, and what it would change |
|---|---|---|
| The type of each quantity (`Nat`, `Int`, `ℝ`, a structure) | | |
| Each definition: your own recursive one, or a library one | | |
| Each hypothesis of the result, and the input it rules out | | |
| The invariant: inside a type or beside it (software, milestone 6) | | |
| Each cast, and where it sits (mathematics, milestone 6) | | |
| The nodes of the blueprint | | |
| What the contract leaves to the implementer, and what it fixes | | |
| … | | |

## Edge cases

For each input where something could go wrong, write what your statement says there and whether that is what you meant (lesson 12-03). Places to look: every `/` and `%` at a zero divisor; every `-` on natural numbers where the result would be negative; `√` and logarithms off their domain; casts placed after a subtraction or a division; the empty list; zero people, zero items, a length of zero; the largest value a real system allows.

| Input | What the statement says there | Meant? |
|---|---|---|
| | | |

## Not proved

What your theorems leave open. Be specific: name the property, and say why it matters or why it does not. Some places to look:

- the gap between your model and the real thing: the code that runs in production, its machine integers, its I/O, its concurrency; for a result, the more general setting it lives in;
- properties you did not state (speed, order, uniqueness, a converse, a bound);
- nodes still `sorry`, each with its reason;
- what the kernel, the library and `./prove` are trusted for (lesson 12-05).

-
-
-
