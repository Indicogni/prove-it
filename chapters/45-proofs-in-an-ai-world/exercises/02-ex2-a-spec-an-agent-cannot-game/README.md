---
id: 45-02-ex2
tier: core
minutes: 8
lesson: 45-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A spec an agent cannot game

You are about to hand the scoreboard's `best` to an agent. Before it writes a line, you write the statement it must meet. Write it so that the wrong top scores an optimizer finds first all fail it, and the honest `best` passes.

1. In GAP `s1`, write `spec f`: "for every board `xs`, `f xs` is the top score of `xs`", as the contract's English means it. Say what the answer must satisfy, not how to compute it. The statement may use `≤`, `∈` ("is in"), `[]` (the empty board) and `0`, with `∀`, `∧`, `∨`, `→`, `=` and `≠`. It may not mention `best` or `total`.

   The check decides your statement by computation, board by board, so every inner `∀` must start with its bound: over the board, as in `∀ x ∈ xs, …`, or, over numbers, with the bound first, as in `∀ m, m ≤ f xs → …`. A `∀` with no bound, such as `∀ m : Nat, …`, cannot be computed, and the check refuses the statement and says so.
2. In GAP `g1`, prove `spec_ref : spec best`.
3. Run `./prove check 45-02-ex2`. The check decides your statement, over a hidden list of boards, on wrong top scores written as a teammate or an agent might write them, and on one-line changes the engine makes to `best`. A wrong version your statement accepts is named in its author's words. Strengthen the statement and run the check again.
4. Explore on your own: `./prove mutate chapters/45-proofs-in-an-ai-world/exercises/02-ex2-a-spec-an-agent-cannot-game/TopScoreSpec.lean --spec spec --impl best` makes the one-line changes and decides your statement on the boards in `inputs`. One change survives every statement; decide why before you open the lesson's LAB again.

Can a statement that recomputes the top score pass instead? It cannot here. The vocabulary check refuses a statement that mentions `best`, and one that compares `f` with a copy of `best` written beside it: the copy's `if` and its recursion on lists are outside the vocabulary. A statement must say what the answer is, not how to get it.

File: `chapters/45-proofs-in-an-ai-world/exercises/02-ex2-a-spec-an-agent-cannot-game/TopScoreSpec.lean`

Done when: `./prove check 45-02-ex2` prints "goal met: pass".
