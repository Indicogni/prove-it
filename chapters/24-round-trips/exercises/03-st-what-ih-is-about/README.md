---
id: 24-03-st
tier: read-state
minutes: 6
lesson: 24-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What the hypothesis is about

`takeExact_sound` says that when `takeExact n xs` answers `some (chunk, rest)`, the chunk has `n` items and `chunk ++ rest` is `xs`. Its proof is in `chapters/24-round-trips/examples/TakeExactLemmas.lean`: induction on `n`, with `xs` and `chunk` generalized, and a step that uses `takeExact_cons_some`, one step of `takeExact` read back from its answer. The steps carry anchors in the source (`-- @at …`): `t1` on the induction, `z1` to `z5` in the case for zero, `s1` to `s6` in the step case, and `k1` to `k8` in `takeExact_cons_some`. Read the proof state at each one: open the file and put the cursor at the end of each line, or run

```sh
./prove goals chapters/24-round-trips/examples/TakeExactLemmas.lean
```

Answer three questions in `ANSWERS.toml`, in this folder:

1. `ih_binders`: in the step case of `takeExact_sound`, the induction hypothesis `ih` starts with `∀`. Which variables does it quantify over? Give their names, separated by a space.
2. `peel_some`: in `takeExact_cons_some`, give the anchor of the step after which no hypothesis has `some` on both sides any more.
3. `h2_after_k5`: what is the type of `h2` right after the step at `k5`? Write it as the Infoview shows it.

File: `chapters/24-round-trips/exercises/03-st-what-ih-is-about/ANSWERS.toml`

Done when: `./prove check 24-03-st` prints "goal met".
