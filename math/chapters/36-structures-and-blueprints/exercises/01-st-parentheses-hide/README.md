---
id: 36-01-st
tier: read-state
minutes: 6
lesson: 36-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Parentheses hide

A teammate proves `b * a⁻¹ * a = b` in every `MyGroup`. The goal has `a⁻¹` right next to `a`, so their first line rewrites with the inverse law, `rw [MyGroup.inv_mul_cancel]`. Lean stops on that line.

Read their attempt, `math/chapters/36-structures-and-blueprints/demos/ParenthesesHide.lean`, or its output:

```sh
./prove check math/chapters/36-structures-and-blueprints/demos/ParenthesesHide.lean
```

1. In `ANSWERS.toml` in this folder, under `pattern`, write the pattern Lean looked for, as the message prints it. Copy it from Lean's message rather than typing `⁻¹` by hand.
2. Under `grouping`, write the goal's left side `b * a⁻¹ * a` with the parentheses Lean puts in. Spaces do not matter; copy `a⁻¹` from the message.
3. Under `first_law`, name the law to rewrite with before the inverse law, so that its pattern appears.
4. Prove the statement in `CancelOnTheRight.lean` (GAP `g1`) with `rw`: the teammate's rewrite, with the missing step first.

The file is `math/chapters/36-structures-and-blueprints/exercises/01-st-parentheses-hide/CancelOnTheRight.lean`.

Done when: `./prove check 36-01-st` prints "goal met: pass".
