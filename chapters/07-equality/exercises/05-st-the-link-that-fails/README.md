---
id: 07-05-st
tier: read-state
minutes: 6
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The link that fails

A teammate counts the items in `n + 1` batches of `k` items, writes the count as `k + k * n`, and proves it with a four-link `calc`. Lean refuses one link. Read the attempt, `chapters/07-equality/demos/BatchCalcAttempt.lean`: Lean's message is the comment directly above the `example`, captured there by `#guard_msgs`.

1. In `ANSWERS.toml`, under `[failing_link]`, write the right side of the link Lean refused, the term after `_ =`, as it appears in the chain. Under `[pattern]`, write the pattern the message says the teammate's rule would have searched for, as Lean prints it: the pattern alone, without backticks, not the whole equation.
2. In `LinkThatFails.lean`, prove the same statement, `batch_items`, with the same chain. Each reason is a GAP. Three of the teammate's four reasons are right as written; for the fourth, read the link's goal and the rule the teammate cited, and decide which direction the rule must be used in.
3. In `chapters/07-equality/NOTES.md`, under 07-05, write one sentence: why the right side of the chain matching the goal did not save the proof.

The check grades both files together, asks for a rewrite in the proof, and refuses `omega` here: every link has a rewrite as its reason.

Repo paths: `chapters/07-equality/exercises/05-st-the-link-that-fails/LinkThatFails.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 07-05-st` prints "goal met: pass".
