---
id: 42-01-ex1
tier: warm-up
minutes: 5
lesson: 42-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pin the simp

The file holds a copy of version 1 of the quota library: a `Quota` with `used` and `limit`, `remaining` (what is left, 0 once `used` passes `limit`), `charge`, `reset`, and the lemmas about them, most of them tagged `@[simp]`. Two client theorems follow. Today a bare `simp` would help with both. Tomorrow the library may tag or untag a lemma, and a bare `simp` would then leave a different goal, as in lesson 42-01. Write proofs that name what they use.

1. In each GAP, write `simp?` first and look at its suggestion: in your editor it is the "Try this" line under the tactic; in the terminal, `./prove check 42-01-ex1` prints it. It lists the lemmas `simp` used.
2. Replace `simp?` by the `simp only […]` it suggests.
3. In `three_charges_bound`, the pinned `simp only` leaves a goal about truncated subtraction. Close it with the tactic for linear arithmetic over `Nat` (lesson 07-05). In `reset_then_charge`, the `simp only` line closes the goal by itself.

This item refuses a bare `simp`, a `simp?` left in the file, `simp_all` and `grind`; `simp only` is allowed. Each proof must use the library lemmas that its `simp?` names: a proof that unfolds `remaining` and `charge` by their definitions skips the skill, and the check says so.

File: `chapters/42-proof-engineering/exercises/01-ex1-pin-the-simp/PinTheSimp.lean`

Done when: `./prove check 42-01-ex1` prints "goal met: pass".
