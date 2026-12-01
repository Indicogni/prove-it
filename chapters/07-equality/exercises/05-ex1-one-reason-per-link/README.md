---
id: 07-05-ex1
tier: warm-up
minutes: 5
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# One reason per link

Two `calc` chains. Every link's terms are written for you; each GAP is the reason for one link.

1. `chain3`: three equations, `h1 : a = b`, `h2 : b = c` and `h3 : c = d`, joined into `a = d`. This `calc` is a whole proof term, with no `by` in front, so each reason is a term: a hypothesis whose type is exactly that link. Fill gaps `g1`, `g2` and `g3`.
2. `zero_one_swap`: `a + 0 + b * 1 = b + a`, one library equation from lesson 07-02 per link. The first link removes the `+ 0`, the second the `* 1`, the third swaps the sum. Fill gaps `g4`, `g5` and `g6`. Each link has one reason; a `rw` with one library equation is the intended one.

`omega` is switched off for this item: the point is to give each link its own reason. A witness at the end of the file applies `chain3` to concrete numbers, so its hypotheses can all hold at once; `./prove check` proves it once your gaps are filled.

The file is `chapters/07-equality/exercises/05-ex1-one-reason-per-link/OneReasonPerLink.lean`. Edit only the GAP regions.

Done when: `./prove check 07-05-ex1` prints "goal met: pass".
