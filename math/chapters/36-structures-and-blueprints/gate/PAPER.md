<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 36 paper item: the right inverse, from laws on the left

This part is graded by you, against "36-gate paper rubric" in
`math/chapters/36-structures-and-blueprints/HINTS.md`. Write your answers in your own `NOTES.md`
or on paper, then open the rubric.

## 1. The proof in prose

The claim: let `G` be a set with an associative multiplication, an element `1` with `1 · a = a`
for every `a`, and for every `a` an element `a⁻¹` with `a⁻¹ · a = 1`. Then `a · a⁻¹ = 1` for
every `a`.

Write the proof for a reader who knows what a group is on paper and nothing about Lean: one
equality per line, each with the law it uses. If you state a lemma on the way, state it on its own
line first, prove it, then use it. If you are stuck on the plan, hint 2 of `36-gate` suggests one;
the rubric marks the proof whichever plan it follows.

## 2. Why not cancel?

In a group you would prove `a · a⁻¹ = 1` by cancelling `a⁻¹` on the left of `a⁻¹ · (a · a⁻¹) =
a⁻¹ · 1`. In two or three sentences: which law does the right-hand side of that equation use,
and why is it not available here?

## 3. The right identity

Once you have `a · a⁻¹ = 1`, prove `a · 1 = a` in one chain of four equalities, naming the law
each one uses.

## 4. One law fewer

Suppose `G` has only associativity and the left identity `1 · a = a`, and no inverses at all. In
one or two sentences: is every such `G` a group? Give a small example, or say why none exists.
