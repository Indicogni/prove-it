---
id: 30-04-ex1
tier: warm-up
minutes: 5
lesson: 30-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Same lemma, other numbers

Lesson 30-04 used one Mathlib lemma, `two_mul_le_add_sq`, for the two-squares inequality over the real numbers. Its statement starts `{R : Type u}`, then six square-bracket arguments, then `(a b : R)`. Here you use the same lemma for three more number systems, then write out every slot once.

1. `on_rationals`, `on_integers`, `on_naturals`: close each goal with one `exact` line that applies `two_mul_le_add_sq` to the theorem's two variables. Before you run it, say which type Lean will put in the slot `R`, and where it reads that type from.
2. `on_reals_spelled_out`: one `exact` line that starts with `@`, which makes every argument explicit, then names the type, writes one `_` for each square-bracket argument (count them on the card), and ends with `a b`. Each `_` asks Lean to fill that slot by instance search, as it does when you leave the brackets out.

Each proof is a single tactic. The search tactics (`exact?`, `apply?`, `rw?`, `show_term`, `hint`), `simp` in all its forms, `omega`, `decide` and `grind` are turned off. If you miscount the `_`, read Lean's message: it tells you which argument landed in the wrong slot.

What the check enforces in step 2: one tactic that names `two_mul_le_add_sq`. It cannot yet tell the `@` form from the plain line of step 1, so it accepts any correct line there (a request to the engine is open). The `@` form is the practice: compare your line with the solution's, `math/solutions/chapters/30-meeting-mathlib/exercises/04-ex1-same-lemma-other-numbers/SameLemmaOtherNumbers.lean`, once you pass.

The file is `math/chapters/30-meeting-mathlib/exercises/04-ex1-same-lemma-other-numbers/SameLemmaOtherNumbers.lean`.

Done when: `./prove check 30-04-ex1` prints "goal met: pass".
