---
id: 42-05-ex2
tier: core
minutes: 8
lesson: 42-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Blueprint first

The file holds the quota, `charge`, `reset`, the event log (`Event`, `apply`, `replay`) and two cost functions: `Event.cost` (a charge costs its amount, a reset nothing) and `cost` (the sum over a log). The main theorem is locked:

```lean
theorem used_after_log (es : List Event) (q : Quota) (h : q.used + cost es ≤ q.limit) :
    (replay es q).used ≤ q.limit := by
```

In words: if what is used, plus what the log costs, fits in the limit, then after the log `used` is still within the limit. Here is its blueprint on paper:

| Node | Claim in words | Uses |
|---|---|---|
| `used_apply_le` | one event adds at most its cost to `used` | nothing (a leaf) |
| `used_replay_le` | a log adds at most its cost to `used`, from any starting quota | `used_apply_le` |
| `used_after_log` | the main theorem | `used_replay_le` |

1. In the `helpers` region, state `used_apply_le` and `used_replay_le` in Lean, each with `sorry` as its proof. Run `./prove deps chapters/42-proof-engineering/exercises/05-ex2-blueprint-first/BlueprintFirst.lean` and read the graph: two `sorry` nodes, and no edge between theorems yet, because a `sorry` proof cites nothing. The planned edges are the table's.
2. Prove the main theorem from `used_replay_le` (GAP `g1`). Run `./prove deps` again: the main theorem now has its edge to `used_replay_le`, and it is blocked, not `sorry`. If the proof does not go through, your statement of `used_replay_le` is too weak: change the statement, not the main theorem.
3. Prove the leaf, then the middle node. The last `./prove deps` shows every node proved.

The main theorem's proof must cite `used_replay_le` by that name. State each node with its arguments in the order of the table's claims, `(e : Event) (q : Quota)` and `(es : List Event) (q : Quota)`: the check derives each claim of the table from your statement, so a statement that says less, or the main theorem in disguise, does not pass. The witness at the end of the file applies the main theorem to a log of three events, so the hypothesis can hold.

File: `chapters/42-proof-engineering/exercises/05-ex2-blueprint-first/BlueprintFirst.lean`

Done when: `./prove check 42-05-ex2` prints "goal met: pass".
