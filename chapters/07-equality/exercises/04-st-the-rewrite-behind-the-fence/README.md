---
id: 07-04-st
tier: read-state
minutes: 6
lesson: 07-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The rewrite behind the fence

A fee function takes two inputs, a base price and a fee, and returns `base + (0 + fee)`. A teammate wanted to show it is the plain sum: `(fun base fee => base + (0 + fee)) = (fun base fee => base + fee)`, with both sides written out in the file. They named the first input with `funext base`, wrote `rw [Nat.zero_add]`, and Lean refused.

Read their attempt and Lean's message in `chapters/07-equality/demos/OneFenceLeft.lean`. The message is the comment above the `example`; look at the goal it prints after `funext base`.

Four candidate reasons for the refusal:

| Letter | Reason |
|---|---|
| a | `Nat.zero_add` is about numbers, and the two sides of the goal are functions. |
| b | `funext base` turned the goal into an equation between numbers, and that equation has no `0 + ?n` in it. |
| c | The only `0 + fee` sits inside `fun fee =>`, and `fee` is not a name in the goal's context, so `rw` cannot fill the hole `?n` with it. |
| d | `rw` rewrites only the left side of an equation, and the right side has no `0 + fee`. |

1. In `ANSWERS.toml`, under `[why]`, write the lowercase letter of the reason the rewrite failed.
2. Prove the statement in `chapters/07-equality/exercises/04-st-the-rewrite-behind-the-fence/RewriteBehindFence.lean`. `funext` accepts more than one name, one per input it introduces.

Done when: `./prove check 07-04-st` prints "goal met: pass".
