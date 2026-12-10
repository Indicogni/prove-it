---
id: 44-01-st
tier: read-state
minutes: 6
lesson: 44-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read the tree

`chapters/44-writing-tactics/demos/DvdAddRightTree.lean` prints the type of a library fact, `Nat.dvd_add_right`, in two ways: as `#check` shows it, and as a tree with one node per line, made by the same `showTree` function as `GoalAsData.lean`. Open the file and put the cursor on each `#eval`, or read the comment above each `#guard_msgs`, which holds the same text. The statement has binders `{a b c : Nat}` and `h : a ∣ b`, and a conclusion that is an "if and only if" (`↔`, read "if and only if", typed `\iff`).

Before you look at the tree, predict each answer from lesson 44-01. Then write in `ANSWERS.toml`, between the quotes:

1. `conclusion_root`: the constant at the root of the conclusion, the part of the tree below the last `forallE`. Write its full name, as the tree prints it.
2. `bvar2_in_h`: in the binder type of `h`, the tree has a `bvar 2`. Which of `a`, `b`, `c`, `h` does it stand for?
3. `bvar2_in_sum`: in the conclusion, the `+` of `b + c` is the `HAdd.hAdd` application, and its last two arguments are `bvar 2` and `bvar 1`. Which variable does that `bvar 2` stand for?
4. `forall_count`: how many `forallE` nodes the tree holds. A number.
5. `goal_list_monad`: not from the tree, from the lesson's stack. Which monad's state holds the list of goals, so that `#eval` cannot run its programs outside a proof? Write its name.

Files: `chapters/44-writing-tactics/exercises/01-st-read-the-tree/ANSWERS.toml`; the tree comes from `chapters/44-writing-tactics/demos/DvdAddRightTree.lean`, which you only read.

Done when: `./prove check 44-01-st` prints "goal met: every answer matches the protected answers".
