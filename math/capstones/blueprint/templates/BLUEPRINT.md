<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Blueprint

Option: (a) primes that leave remainder 3, or (b) a bounded monotone sequence converges. Delete the one you did not take.

A blueprint is the plan of a formalization: one Lean statement per sentence of the paper proof, each with a name, and the arrows that say which statement's proof uses which (lesson 36-05). Write the first two sections **before** you prove anything. The point is to commit to a plan that Lean has checked, then to see whether you kept to it. The `RUBRIC.md` skills this file shows: **abstraction** (the nodes you chose) and **reading-goals** (what `./prove deps` told you at each stage).

## The paper proof, sentence by sentence

| # | The sentence, in your words | Node (Lean name) | Uses (nodes) |
|---|---|---|---|
| 1 | | | |
| 2 | | | |
| 3 | | | |
| 4 | | | |
| 5 | | | |
| 6 | | `exists_prime_mod_four_eq_three_gt` in (a), `tendsTo_sSup` in (b) | |
| 7 | | (b) only: `tendsTo_iff_tendsto`; the second form `tendsto_sSup` uses it | |

Extra nodes of your own, if any, with the sentence each one serves:

-

## The graph

Draw it in text, one arrow per line, from the node whose proof uses another to the node it uses, for example `main → node 3`. Mark the leaves (nodes whose proofs use no other node), and the node that everything else waits for.

```text
```

## The stages, as `./prove deps` printed them

Paste the whole output of `./prove deps` on your option's file (`math/capstones/blueprint/primes/PrimesThreeModFour.lean` or `math/capstones/blueprint/monotone/BoundedMonotone.lean`) at each moment. Under each, one sentence: what changed, and which node you prove next and why.

### Stage 1: every statement written, every node `sorry`

```text
```

### Stage 2: the leaves proved

```text
```

### Stage 3: everything proved

```text
```

## Did the plan hold?

Which node did you restate, add, split or drop after you started proving, and why? A statement you had to change is the most useful thing this file can record: what did you not see on paper? If none changed, say which node came closest.

## Compare (after you pass)

The course's own blueprint of option (a) is in `math/solutions/capstones/blueprint/primes/stages/`, at the same three stages: `Plan.lean`, `Leaves.lean` and `Done.lean`. Run `./prove deps` on each and compare the output with yours: the nodes, the arrows and the order. For option (b), run `./prove deps` on the reference, `math/solutions/capstones/blueprint/monotone/BoundedMonotone.lean`, and compare it with your last stage. Where yours differs, is either one better, and why?
