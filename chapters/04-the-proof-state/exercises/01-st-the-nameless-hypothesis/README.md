---
id: 04-01-st
tier: read-state
minutes: 6
lesson: 04-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The nameless hypothesis

A teammate wrote a proof that takes its hypothesis with `fun _ =>`, then tried to use it by the name the proof state shows. Lean refuses it. Read the attempt, `chapters/04-the-proof-state/demos/DaggerCannotBeTyped.lean`:

```sh
./prove check chapters/04-the-proof-state/demos/DaggerCannotBeTyped.lean
```

Then open the file in the editor and put the cursor at the start of the `exact` line, to see the proof state there.

1. Run `./prove notes 04` once (it writes `chapters/04-the-proof-state/NOTES.md` and never overwrites your answers). Under 04-01, write which line Lean reports an error on, what the proof state there calls the hypothesis, and why the name in the proof state cannot be typed.
2. Prove `keep_signed` in the starter: fill the one GAP with a term proof that gives each condition a name you can type and returns the right one.

`trivial` is turned off for this item, so the naming is yours to do.

Repo path: `chapters/04-the-proof-state/exercises/01-st-the-nameless-hypothesis/NamelessHypothesis.lean`

Done when: `./prove check 04-01-st` prints "goal met: pass".
