---
id: 43-03-ex3
tier: stretch
minutes: 20
lesson: 43-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A bounds family

Programs guard their values with small functions: a clamp, a subtraction that stops at zero, an index that wraps around a ring buffer. The file supplies three of them, `clamp`, `satSub` and `nextIndex`. Write one tactic, `bounds`, that proves range facts about each, and build it so that a fourth function would need one more rule and no change to the others.

1. In the GAP `s1`, declare `bounds` with `syntax` (category `tactic`, no arguments), then give it its meaning with `macro_rules`. One rule per function is the design this item advises, not a rule the check enforces: a single rule that handles all three functions also passes. What one rule per function buys is the next change: a fourth function means one more rule, written by whoever adds the function, with no edit to yours. For that, each rule should throw on a goal that does not mention its function, so that Lean falls back to the next one.
2. Prove `clamp_le_hi`, `satSub_le` and `nextIndex_lt` with the single line `bounds`.
3. Run the check. The course's hidden checks use `bounds` on facts the file does not state, for each function, with the function in the goal or in a hypothesis.

Every tactic you have met is allowed in the rules except `sorry`; no rule may need `split`.

A macro you write runs while Lean reads the file, during your check too.

File: `chapters/43-macros/exercises/03-ex3-a-bounds-family/Bounds.lean`

Done when: `./prove check 43-03-ex3` prints "goal met: pass".
