---
id: 30-05-st
tier: read-state
minutes: 6
lesson: 30-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two errors, one cause

A teammate wanted `0 ≤ a - b` for natural numbers `a` and `b`, from `h : b ≤ a`. They found `sub_nonneg`, which states `0 ≤ a - b ↔ b ≤ a`, and wrote `sub_nonneg.mpr h`. Lean refused it with two errors, and the second follows from the first. Their attempt is `math/chapters/30-meeting-mathlib/demos/NatSubHasNoGroup.lean`. Read both messages in your editor, or run

```sh
./prove check math/chapters/30-meeting-mathlib/demos/NatSubHasNoGroup.lean
```

Then read the fences of `math/chapters/30-meeting-mathlib/demos/HiddenDifferences.lean` that print the same subtraction under `set_option pp.all true`, and its failed `rw [sub_nonneg]`. Write in `ANSWERS.toml`, between the quotes:

1. `missing_instance`: the type class instance Lean failed to find. Copy it from the first message.
2. `fix_first`: which of the two errors do you fix first, and why does the other one go with it? Write `a`, `b`, `c` or `d`, from the choices in `ANSWERS.toml`. Lesson 30-05, "Two errors, one cause", reads this pair.
3. `nat_sub_instance`: under `pp.all`, the instance that `HSub.hSub` uses for subtraction on ℕ.
4. `rw_pattern`: which pattern did `rw [sub_nonneg]` look for in the goal `a - b ≥ 0`? Write `a`, `b` or `c`, from the choices in `ANSWERS.toml`.

Then open `TwoErrors.lean`. On ℕ, `0 ≤ a - b` holds for every `a` and `b`, because subtraction stops at zero, so the teammate's statement says nothing about `h`. The statement they meant is about the integers that `a` and `b` stand for, and it is supplied: `0 ≤ (a : ℤ) - (b : ℤ)`. Prove it inside the GAP. `omega`, which would hide the point, and the search tactics are turned off; `sub_nonneg` and the card of `Nat.cast_le` (shown in lesson 30-05 and in `math/chapters/30-meeting-mathlib/demos/HiddenCards.lean`) are what you need.

Files: `math/chapters/30-meeting-mathlib/exercises/05-st-two-errors-one-cause/TwoErrors.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 30-05-st` prints "goal met: pass".
