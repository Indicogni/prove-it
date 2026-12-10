<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 46 paper item: too many dimensions to keep

This part is graded by you, against "46-gate paper rubric" in
`math/chapters/46-mathlib-in-depth/HINTS.md`. Write your answers in your own `NOTES.md` or on
paper, then open the rubric.

## 1. The proof in prose

The claim: let `V` and `W` be finite-dimensional vector spaces over the same field, with
`dim W < dim V`, and let `f : V → W` be linear. Then `f` sends some nonzero vector of `V` to zero.
In the gate it is `nullity_pos_of_finrank_lt`.

Write the proof in four to six sentences, for a reader who knows what a vector space, a linear map
and a dimension are, and nothing about Lean. Use the rank–nullity theorem as a stated black box:
quote it once, with its hypotheses, and do not prove it. Your proof must:

- say where the kernel and the range of `f` live, and which dimension rank–nullity adds them up to;
- bound the dimension of the range, and say why that bound holds;
- end with a nonzero vector in the kernel, and say why a subspace of positive dimension has one.

## 2. Where each hypothesis is used

Point to the sentence of your proof that uses each of: `V` finite-dimensional, `W`
finite-dimensional, `dim W < dim V`. Lesson 46-01 says what `finrank` is on a space with no finite
basis. For an infinite-dimensional `W`, the textbook hypothesis `dim W < dim V` never holds, so the
textbook theorem says nothing about such a `W`. In one or two sentences: what is `finrank K W` in
Lean for such a `W`, and why would `finrank K W < finrank K V` then hold for a map whose kernel is
`0`, so that the Lean statement without `[FiniteDimensional K W]` would be false?

## 3. A map the lessons did not solve

The map `g` sends `(x, y, z)` to `(x + 2y, y − z)`, from `ℚ³` to `ℚ²`. It is linear, and the claim
applies to it. Find a nonzero vector that `g` sends to `(0, 0)` by hand, show the check, and say
which vectors of `ℚ³` all such vectors are multiples of.

## 4. What the theorem does not say

In one or two sentences: the claim gives you a nonzero vector in the kernel. Does its proof tell
you which vector? What does the claim say about a linear map from `ℚ³` to `ℚ³`?
