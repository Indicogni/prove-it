---
id: rep-07
tier: rep
minutes: 10
lesson: 10-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-07: simp only, from simp?

**The skill.** `simp` rewrites with every lemma tagged `@[simp]`, a set that grows with each library release, so a proof by bare `simp` can break when the library changes. `simp?` runs `simp` and prints the `simp only [...]` call with exactly the lemmas it used; pasting that call pins the proof (lesson 10-01). The suggestion is a starting point: read the lemma names, and delete any you can. On paper, this is the difference between "by routine simplification" and naming the facts used, which a reader, and a later version of the library, can check one by one.

**The task.** `CartLines.lean` has two goals that bare `simp` closes. Bare `simp`, `simp_all`, `simpa`, `omega` and `decide` are switched off for this rep, and `simp?` must not stay in the file (the grader refuses a search tactic left in a proof). In your editor, write `simp?` in the GAP, read the suggestion in the Infoview, click it or paste it, and delete the `simp?`. The grader requires a `simp only` in each proof.

File: `drills/reps/07-simp-only-from-simp/CartLines.lean`

Done when: `./prove check rep-07` prints "goal met: pass".
