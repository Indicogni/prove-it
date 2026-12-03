---
id: 35-03-st
tier: read-state
minutes: 6
lesson: 35-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which terms are left

The demo `math/chapters/35-limits/demos/TailOnly.lean` starts a proof that a sequence with a limit is bounded, splits on whether the index `n` is past the threshold `N`, closes one case and stops. Read it, do not change it. Open it in your editor and put the cursor at the end of the `by_cases` line (anchor `t3`), or print the state before and after that line in the terminal:

```sh
./prove goals math/chapters/35-limits/demos/TailOnly.lean@t3
```

Then take one concrete sequence with a limit:

- `a 0 = 100`, and `a n = 0` for every index `n ≥ 1`. It tends to `L = 0`.

Answer three questions in `ANSWERS.toml`, next to this README, between the quotes:

1. `case_left`: Lean reports one goal of the demo as unsolved. What is the name of its case? Write the word after `case`.
2. `index_breaks_bound`: for this sequence and `L = 0`, at which index `n` does `|a n| ≤ |L| + 1` fail? Write a number.
3. `smallest_bound`: for the same sequence, what is the smallest `C` with `|a n| ≤ C` for every index `n`? Write a number.

The file is `math/chapters/35-limits/exercises/03-st-which-terms-are-left/ANSWERS.toml`. There is no Lean to write.

Done when: `./prove check 35-03-st` prints "goal met".
