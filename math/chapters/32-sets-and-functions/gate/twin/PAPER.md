<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 32 twin paper item: where the map law breaks for relations

This part is graded by you, against "32-gate-twin paper rubric" in
`math/chapters/32-sets-and-functions/HINTS.md`. Write your answers in your own `NOTES.md` or on
paper, then open the rubric.

## 1. A counterexample in prose

The gate proves that for a map `f`, `f '' (s ∩ f ⁻¹' t)` equals `f '' s ∩ t`. The twin proves only
`relImage r s ∩ t ⊆ relImage r (s ∩ relPreimage r t)` for a relation. Show that the other
inclusion can fail. Give a relation on small sets (two or three elements on each side are enough),
a set `s` of inputs, a set `t` of outputs, and one output that is in `relImage r (s ∩ relPreimage r t)`
and not in `t`. Write it as a short table or list of the pairs the relation relates, then check
each membership in one sentence.

## 2. Which hypothesis repairs it

Your counterexample uses an input related to two different outputs. Say, in two or three
sentences, which extra hypothesis on `r` makes the other inclusion true again, and prove it in
prose: start from an output on the left side, and say where the hypothesis is used. (Compare
`OneToOne` in the twin file: is it the hypothesis you need, or its mirror image?)

## 3. The diagonal for relations

`cantor_rel` says that no relation `r` on `α` has every predicate on `α` among its rows `r a`. In
three or four sentences, say which predicate the proof uses, what the hypothesis gives at the
input `a` that is supposed to match it, and why "`r a a` if and only if not `r a a`" is a
contradiction without excluded middle.
