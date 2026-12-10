---
id: 41-03-ex3
tier: stretch
minutes: 15
lesson: 41-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Diaconescu, step by step

The chapter's Stretch: Diaconescu's argument from lesson 41-03, written by you in two pieces. The file supplies the two predicates on propositions ("is `True`, or `p`" and "is `False`, or `p`"), what `Classical.choose` promises about its pick for each (`pickU_spec`, `pickV_spec`), and `pick_congr`: equal predicates get equal picks.

1. `picks_agree`: when `p` holds, the two picks are the same proposition. Show that the two predicates are equal; that takes one axiom for the functions and one for the propositions.
2. `em''`: `p ∨ ¬p` for every `p`. Split on what each spec says. In one case the picks are `True` and `False`; ask what `picks_agree` would then claim.

This item admits the standard three axioms, since the argument uses choice by design. Try not to reread the lesson's proof while you write; the paper proof in the lesson is the plan.

File: `chapters/41-under-the-hood/exercises/03-ex3-diaconescu-step/DiaconescuStep.lean`

Done when: `./prove check 41-03-ex3` prints "goal met: pass".
