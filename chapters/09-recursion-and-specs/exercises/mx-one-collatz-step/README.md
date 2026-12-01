---
id: 09-mx
tier: mixed
minutes: 15
lesson: 09-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# One Collatz step

`collatzNext` is one step of the Collatz walk from this chapter's opening: halve an even number,
send an odd number `n` to `3 * n + 1`. Three facts about one step follow, and they do not all
need the same moves. Before you write a line, decide for each which moves it needs, and write
your choice down; then prove it.

1. `collatzNext_double`: for every `n`, one step from `2 * n` lands on `n`. `∀` is read "for all"
   (typed `\forall`).
2. `collatzNext_odd_even`: one step from an odd number lands on an even number. `%` is read "mod":
   `n % 2` is the remainder when `n` is divided by 2.
3. `odd_to_sixteen`: some odd number reaches 16 in one step. `∃` is read "there exists" (typed
   `\exists`), and `∧` is read "and" (typed `\and`).

Each proof body is one GAP. The statements, `collatzNext` and the witness
`collatzNext_odd_even_witness` are locked.

Repo path: `chapters/09-recursion-and-specs/exercises/mx-one-collatz-step/CollatzStep.lean`

Done when: `./prove check 09-mx` prints "goal met: pass".
