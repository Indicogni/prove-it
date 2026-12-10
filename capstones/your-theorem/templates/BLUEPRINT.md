<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Blueprint

Claim: one sentence, as you would say it to a colleague.

A blueprint is the plan of a proof: one Lean statement per sentence of the paper argument, each with a name, and the arrows that say which statement's proof uses which. Write the first two sections **before** you finish the proofs. The point is to commit to a plan that Lean has checked, then to see whether you kept to it. The `RUBRIC.md` skills this file shows: **abstraction** (the nodes you chose) and **reading-goals** (what `./prove deps` told you at each stage).

## The argument, sentence by sentence

Write the argument as you would on paper, one claim per sentence, then give each sentence its Lean statement's name. The last row is the result. Add rows as you need them; two nodes besides the result is the least the capstone asks for.

| # | The sentence, in your words | Node (Lean name) | Uses (nodes) |
|---|---|---|---|
| 1 | | | |
| 2 | | | |
| 3 | | | |
| result | | | |

For a claim about code, a sentence is often a fact about a helper: "the loop's helper, started with any `extra`, returns …". The generalization you found at milestone 4 is usually a node of its own.

## The graph

One arrow per line, from the node whose proof uses another to the node it uses, for example `result → node 2`. Mark the leaves (nodes whose proofs use no other node) and the node that most others wait for.

```text
```

## The stages, as `./prove deps` printed them

Paste the whole output of `./prove deps` on your file at each moment, or keep a copy of the file at each stage, in its own namespace (`ClaimPlan.lean` with `namespace ClaimPlan`, `ClaimLeaves.lean` with `namespace ClaimLeaves`, so that the export can build them beside your claim), and paste its output. Under each, one sentence: what changed, and which node you prove next and why.

If a node changed after you wrote stage 1, keep the stage 1 you first wrote, as it was, and paste the restated stage 1 below it; "Did the plan hold?" says which is which.

### Stage 1: every statement written, every node `sorry`, the result proved from them

The result should read `blocked`, with an arrow to each node it cites.

```text
```

### Stage 2: leaves proved, starting with the one that carries the idea

```text
```

### Stage 3: everything proved (or everything but the nodes "Not proved" names)

```text
```

## Did the plan hold?

Which node did you restate, add, split or drop after you started proving, and why? A statement you had to change is the most useful thing this file can record: what did you not see on paper? If none changed, say which node came closest.
