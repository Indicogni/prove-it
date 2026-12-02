---
id: 36-02-st
tier: read-state
minutes: 6
lesson: 36-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The instance climb

`math/chapters/36-structures-and-blueprints/demos/InstanceClimb.lean` makes the four rotations `Rot` a Mathlib `Group` with one `instance`. Nobody writes an instance of `Monoid Rot`. The file's last command asks Lean for one anyway, with the search traced, and the trace is pinned under `#guard_msgs` above it.

Read the trace in the file, or in the editor with the cursor on `#synth Monoid Rot`. Each `apply` line names an instance Lean tried on a goal, and each `new goal` line names what that instance still needs. Then answer three questions in `ANSWERS.toml`, next to this README, between the quotes. Copy each name as the trace prints it, without the `@`.

1. `first_applied`: the first instance Lean applies to the goal `Monoid Rot`.
2. `new_goal`: the goal that this instance opens.
3. `closed_by`: the instance declared in the file that ends the search.

Before you answer, decide which way you expect the search to run: up from the instance the file declares, or down from the goal it was asked for. Questions 1 and 2 settle it.

The file is `math/chapters/36-structures-and-blueprints/exercises/02-st-the-instance-climb/ANSWERS.toml`. There is no Lean to write.

Done when: `./prove check 36-02-st` prints "goal met: every answer matches the protected answers".
