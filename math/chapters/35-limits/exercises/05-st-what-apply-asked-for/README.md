---
id: 35-05-st
tier: read-state
minutes: 6
lesson: 35-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What apply asked for

`math/chapters/35-limits/examples/Bisection.lean` proves that the cubic `x * x * x - x - 1` has a root in `[1, 2]`, with one `apply` of the intermediate value theorem, the way the lesson found the square root of 2. The lesson shows that proof's code, not its states. Read them in your editor, or print the state before and after one line in the terminal:

```sh
./prove goals math/chapters/35-limits/examples/Bisection.lean:30
./prove goals math/chapters/35-limits/examples/Bisection.lean:33
```

Line 30 is the `apply` (anchor `r1`); line 33 is the `constructor` (anchor `r3`). Compare the state after the `apply` with the card of `intermediate_value_Icc` in the lesson. Then answer three questions in `ANSWERS.toml`, in this folder, between the quotes:

1. `context_hyp`: right after the `apply`, both goals carry one hypothesis in their context. Write its type exactly as Lean prints it.
2. `value_goal`: the goal right after the `apply` that does not ask for continuity, after the turnstile `⊢`, exactly as Lean prints it.
3. `right_goal`: after `constructor`, the goal tagged `case a.right`, after the turnstile `⊢`, exactly as Lean prints it.

File: `math/chapters/35-limits/exercises/05-st-what-apply-asked-for/ANSWERS.toml`

Done when: `./prove check 35-05-st` prints "goal met".
