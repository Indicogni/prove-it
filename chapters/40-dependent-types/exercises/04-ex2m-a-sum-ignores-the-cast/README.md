---
id: 40-04-ex2m
tier: core
minutes: 10
lesson: 40-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A sum ignores the cast

`SumIgnoresCast.lean` holds vectors of natural numbers, read as the terms of a finite sum, and their sum `Vec.sum`. Moving a vector along an equation between lengths, or appending the empty vector, changes its type and leaves its sum alone. The lemma `sum_append` is supplied and proved. Each proof is yours, from a blank, and so is the last statement.

1. `sum_cast` (GAP `g1`): moving `xs` along `h : p = q` keeps its sum. Both lengths are variables.
2. `dvd_sum_cast` (GAP `g2`): if `d` divides the sum of `xs`, it divides the sum of the moved vector. Use `sum_cast`; this is what the lemma is for.
3. Write `EmptyKeepsSum app` in region `s1`: the statement that appending the empty vector with `app`, on the right of any vector of numbers, leaves its sum alone. Say it in a type where both sides agree. Then prove `sum_append_nil : EmptyKeepsSum Vec.append` (GAP `g3`), and `kills_appendBump`: an earlier append, `appendBump`, which adds 1 to every term of the first vector, does not satisfy your statement. Nobody grades your statement by reading it: the grader refutes it on `appendBump` and applies it at every vector.

`grind` and `simp_all` are turned off here: the item asks for the moves themselves, `cases` on an equation between variables and a lemma used where `cases` cannot go.

The file is `chapters/40-dependent-types/exercises/04-ex2m-a-sum-ignores-the-cast/SumIgnoresCast.lean`.

Done when: `./prove check 40-04-ex2m` prints "goal met: pass".
