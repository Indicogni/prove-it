---
id: 31-01-st
tier: read-state
minutes: 8
lesson: 31-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Three moves on real numbers

`math/chapters/31-numbers-and-casts/demos/RealsDoNotCompute.lean` proves `2 + 2 = 4` about natural numbers with `decide`, `rfl` and `simp`, and about integers with `simp`, then tries the three moves on the same equation about real numbers: `decide`, `rfl` and `simp`. Lean refuses all three. Print its report:

```sh
./prove check math/chapters/31-numbers-and-casts/demos/RealsDoNotCompute.lean
```

Read each message to the end, as lesson 31-01 reads them, then write four answers in `ANSWERS.toml`, between the quotes. Copy from the report where you can.

1. `stuck_at`: the term that the `decide` message says reduction got stuck at.
2. `instance`: the message lists the instances `decide` unfolded. Which one is the instance for equality of real numbers? Write its full name.
3. `simp_says`: what Lean says about `simp`, copied from its message.
4. `why`: why do all three moves fail? Write one letter from the list below.

The reasons for question 4:

- A: the equation is false over ℝ: `decide` worked out both sides and found them different, and `rfl` and `simp` report that same fact in their own words.
- B: all three moves have to compute an inverse first, and the inverse on ℝ is `noncomputable`, so none of them can get started.
- C: each move fails for its own reason: `decide` meets a classical decision procedure, `rfl` finds no unfolding that makes the sides one term, and `simp` has no default rule that adds real numerals.

Repo path: `math/chapters/31-numbers-and-casts/exercises/01-st-three-moves-on-real-numbers/ANSWERS.toml`

Done when: `./prove check 31-01-st` prints "goal met: every answer matches the protected answers".
