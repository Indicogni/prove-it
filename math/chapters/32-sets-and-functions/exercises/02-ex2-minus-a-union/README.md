---
id: 32-02-ex2
tier: core
minutes: 8
lesson: 32-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Minus a union

Two equations of sets, each with a blank proof.

1. `diff_union_eq`: taking `t ∪ u` away from `s` leaves the same elements as taking `t` away, taking `u` away, and keeping what both leave. Start with the move that turns an equation of sets into a statement about one element. Each direction is then an element chase: take the hypothesis apart by its connectives and build the goal from the pieces. One half of the chase proves a "not": remember what `¬p` is (lesson 05-03).
2. `suspended_editors_disjoint`: in the share policy, nobody is both an editor who is not suspended and a suspended user. The right side is the empty set `∅`. One direction is a clash between two pieces of the hypothesis; for the other, nothing is in `∅`, and the lesson names the lemma that says so.

`tauto` is allowed, but only after the step that turns each membership into connectives. `simp only [...]` with the membership lemmas you name is allowed; plain `simp` is not. `aesop`, `simp` and the search tactics are turned off. You may add lemmas of your own in the `helpers` region.

Repo path: `math/chapters/32-sets-and-functions/exercises/02-ex2-minus-a-union/MinusUnion.lean`

Done when: `./prove check 32-02-ex2` prints "goal met: pass".
