<!-- UNTRUSTED FIXTURE. A teammate's pull request description for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# feat(SurjectionApi): drop the surjectivity hypothesis from `finrank_ker_of_surjective`

`finrank_ker_of_surjective` asked for a surjective map, and every caller had to prove
surjectivity before it could say anything about a kernel. That is more than the lemma needs.

Counting dimensions works for every linear map: rank–nullity gives
`finrank (range f) + finrank (ker f) = finrank V`, and the range is a subspace of `W`, so its
dimension is at most `finrank W`. Hence `finrank V - finrank W ≤ finrank (ker f)` for every `f`,
as long as `W` is finite-dimensional. I restated the lemma in that form, with the extra instance,
and reproved it in three lines from Mathlib's rank–nullity and `Submodule.finrank_le`.

The surjectivity hypothesis is no longer needed. I left it in the signature for now so that no
call site has to change; a follow-up can remove it. The name is unchanged too, so nothing
downstream breaks.

No `sorry`, standard axioms only, and the lemma builds. Ready for review.
