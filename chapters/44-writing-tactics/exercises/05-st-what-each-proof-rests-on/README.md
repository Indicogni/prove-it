---
id: 44-05-st
tier: read-state
minutes: 6
lesson: 44-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What each proof rests on

Lean prints what a proof rests on when you ask, and a kernel error says where the kernel refused. Four demos of this chapter pin `#print axioms` lines, each in the doc comment above its `#guard_msgs`: `demos/TacticTests.lean`, `demos/ReflectAxioms.lean`, `demos/Simprocs.lean` and `demos/GcdSimproc.lean` (all under `chapters/44-writing-tactics/`). You can also print a file's axiom lines yourself:

```sh
./prove axioms chapters/44-writing-tactics/demos/TacticTests.lean
./prove check chapters/44-writing-tactics/demos/LyingSimproc.lean
```

Predict each answer from lesson 44-05 first. Then write in `ANSWERS.toml`, between the quotes:

1. `rests_on_sorry`: the theorem whose axiom line names `sorryAx`.
2. `rests_on_choice`: which of `and_swap` (ReflectAxioms), `double_21` (Simprocs) and `gcd_12_18` (GcdSimproc) rests on `Classical.choice`.
3. `rests_on_none`: the theorem pinned in these four demos that depends on no axioms at all.
4. `double_axiom`: the one axiom `double_21` in `demos/Simprocs.lean` rests on.
5. `catching_test`: in `TacticTests`, which test notices the admitted goal: `message` (test 1) or `axioms` (test 2).
6. `kernel_line`: the line of `demos/LyingSimproc.lean` that the kernel error points at.
7. `kernel_line_holds`: what that line holds: `theorem` (the theorem's name), `simp` (the simp step) or `simproc` (the simproc).

Then fill the GAP in `AxiomLines.lean`: prove `double 21 = 42`, the claim `reduceDouble` makes, as a term with no `by`, so that the kernel checks it by computing both sides.

Files: `chapters/44-writing-tactics/exercises/05-st-what-each-proof-rests-on/AxiomLines.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 44-05-st` prints "goal met: pass".
