<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 36 twin paper item: the left inverse, from laws on the right

This part is graded by you, against "36-gate-twin paper rubric" in
`math/chapters/36-structures-and-blueprints/HINTS.md`. Write your answers in your own `NOTES.md`
or on paper, then open the rubric.

## 1. The proof in prose

The claim: let `G` be a set with an associative multiplication, an element `1` with `a · 1 = a`
for every `a`, and for every `a` an element `a⁻¹` with `a · a⁻¹ = 1`. Then `a⁻¹ · a = 1` for
every `a`.

Write the proof for a reader who knows what a group is on paper and nothing about Lean: one
equality per line, each with the law it uses. If you state a lemma on the way, state it on its own
line first, prove it, then use it. If you are stuck on the plan, hint 2 of `36-gate-twin` suggests
one; the rubric marks the proof whichever plan it follows.

## 2. Compare with the gate

The gate's paper item proved `a · a⁻¹ = 1` from the laws on the left. In two or three sentences:
which steps of your proof are that proof read from right to left, and which law takes the place
of `1 · a = a`?

## 3. A ring homomorphism sends 0 to 0

The twin's definition of a ring homomorphism says nothing about `0`. Prove on paper that
`f(0) = 0` follows from `f(a + b) = f(a) + f(b)`, in three equalities, and name the property of
the ring `S` that the last step uses.

## 4. Where the argument breaks

Take the natural numbers with `+` and `·`, which have no negatives. In one or two sentences: does
the argument of question 3 still work for a map from `ℕ` to `ℕ` that respects `+`? Say which step
needs care, and whether the conclusion still holds.
