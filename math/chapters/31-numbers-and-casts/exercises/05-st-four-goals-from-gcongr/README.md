---
id: 31-05-st
tier: read-state
minutes: 8
lesson: 31-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The goals gcongr left

`math/chapters/31-numbers-and-casts/demos/GcongrWrongShape.lean` asks `gcongr` to prove `c * a ≤ b * c` for real numbers, from `h : a ≤ b` and `hc : 0 ≤ c`. The statement is true: it is `a * c ≤ b * c` with the first product written the other way round. `gcongr` does not prove it. Print its report:

```sh
./prove check math/chapters/31-numbers-and-casts/demos/GcongrWrongShape.lean
```

Read the report the way lesson 31-05 reads `gcongr`: pair the two sides position by position, then look at what each goal compares. Write four answers in `ANSWERS.toml`.

1. `side_case`: two of the goals compare a part with 0. They are side conditions, added by the lemma for a product whose two factors both change. Copy the case name of the goal `0 ≤ b`, from the line above it.
2. `wrong_pair_case`: what is the case name of the goal `c ≤ b`? Copy it from the line above that goal.
3. `which_follow`: which of the goals follow from `h` and `hc`? One letter from the first list below.
4. `fix`: which change lets `gcongr` prove the statement? One letter from the second list below.

The choices for question 3:

- A: all of them.
- B: only the two goals of the form `0 ≤ …`.
- C: only `c ≤ b` and `a ≤ c`.
- D: none of them; each one fails for some numbers that satisfy `h` and `hc`.

The choices for question 4:

- A: add the hypotheses `0 ≤ a` and `0 ≤ b`, then `gcongr`.
- B: first rewrite `b * c` as `c * b`, so that both sides have `c` on the left; then `gcongr`.
- C: no change to the statement: after `gcongr`, close the four goals with `linarith`, since `h` and `hc` relate the parts.

Repo path: `math/chapters/31-numbers-and-casts/exercises/05-st-four-goals-from-gcongr/ANSWERS.toml`

Done when: `./prove check 31-05-st` prints "goal met: every answer matches the protected answers".
