<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 32: model answer

**The flaw.** The docstring promises an equation, `f '' (s ∩ t) = f '' s ∩ f '' t`, for a
one-to-one `f`. The theorem states only `f '' (s ∩ t) ⊆ f '' s ∩ f '' t`, the inclusion from left
to right. That direction holds for every map, so the proof never needs `hf`, and Lean's
unused-variable linter says so: the warning on `hf` (its text is in
`generated/out/32-sets-and-functions/review/ImageInter.txt`) is the first sign that the
statement is weaker than intended. The course check applies the lemma at an equation and fails
with a type mismatch that shows the two statements side by side: the lemma's `⊆` against the
expected `=`. The PR description calls the failing check unrelated and the warning cosmetic; both
messages are about this lemma.

**The fix.** State `=` and prove both inclusions with `ext y` and `constructor`. The teammate's
chase is the forward half. The backward half is where injectivity enters: a point `y` of
`f '' s ∩ f '' t` is `f a` for some `a ∈ s` and `f b` for some `b ∈ t`, and `f b = f a` gives
`b = a` by `hf`, so `a` is in both sets and `y` is the image of a point of `s ∩ t`. The fixed
proof is `solutions/…/review/ImageInter.lean`.

**The review comment (three sentences).**

> The lemma states `⊆`, which holds for every map, while the docstring and the PR promise the
> equation for one-to-one maps; the linter's warning that `hf` is never referenced is the
> symptom, and the course check's type mismatch shows `⊆` where `=` was expected. The missing
> direction is the one that needs injectivity: two preimages `a ∈ s` and `b ∈ t` of the same
> point are equal by `hf`, so the point comes from `s ∩ t`. When a hypothesis goes unused, read
> the statement before the proof: either the hypothesis is not needed, or the statement says less
> than you meant.

**Why the PR description did not help.** "Two lines, no library lemmas" describes how the proof
was written, not what it proves, and "cosmetic" and "unrelated" explain away the two messages that
were about this lemma. Only the statement and Lean's messages describe what was proved.
