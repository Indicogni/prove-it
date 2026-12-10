<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 46: model answer

**The flaw.** The pull request replaces an equation by an inequality under the same name. Before
it, `finrank_ker_of_surjective` said that the kernel of a surjective linear map has dimension
exactly `finrank K V - finrank K W`. After it, the lemma says only that the kernel has dimension
*at least* that number, for every linear map into a finite-dimensional space. That is a true
lemma, and it is weaker: for a surjective map it gives a lower bound and loses the upper one. A
"generalization" has to imply the statement it replaces, at least where the old hypotheses hold;
this one does not, so every caller that needed the equality loses it.

**What the tools show, before any close reading.** Two messages, both in
`generated/out/46-mathlib-in-depth/review/SurjectionApi.txt`:

- Lean's unused-variable linter warns that `hf` is never referenced. The new proof never uses
  surjectivity, which is how the PR could claim that the hypothesis is "no longer needed". When a
  hypothesis goes unused, read the statement before the proof: either the hypothesis was never
  needed, or the statement now says less.
- The course check below the region, a caller that computes the kernel of a surjective map from
  `ℚ³` to `ℚ²`, fails with "Invalid rewrite argument": `rw` needs an equation, and the lemma now
  hands it an inequality. That caller is exactly the kind of file the PR says "nothing downstream
  breaks" for. Keeping the name kept the callers' text compiling only up to the first use that
  needed what the name used to mean.

The added `[FiniteDimensional K W]` is a second, smaller change: the inequality needs it (the range
must have dimension at most `finrank K W`, and on a space with no finite basis `finrank` is `0`),
while the equation for a surjective map does not.

**The fix.** Restore the statement, and prove it from rank–nullity: surjectivity makes the range
the whole of `W` (`LinearMap.range_eq_top`), whose dimension is `finrank K W` (`finrank_top`), and
`omega` finishes the subtraction.

```lean
theorem finrank_ker_of_surjective [FiniteDimensional K V] (f : V →ₗ[K] W)
    (hf : Function.Surjective f) :
    finrank K (LinearMap.ker f) = finrank K V - finrank K W := by
  have h := LinearMap.finrank_range_add_finrank_ker f
  rw [LinearMap.range_eq_top.mpr hf, finrank_top] at h
  omega
```

The fixed file is `solutions/…/review/SurjectionApi.lean`. The hidden check applies it to the
first-coordinate map from `ℚ²` to `ℚ`, which is surjective, and gets a one-dimensional kernel.

**The review comment (three sentences).**

> This changes what `finrank_ker_of_surjective` states, not only its hypotheses: the equation
> `finrank K (ker f) = finrank K V - finrank K W` became the inequality
> `finrank K V - finrank K W ≤ finrank K (ker f)`, which does not give the equation back for a
> surjective map, so callers that rewrite with the lemma break (the course check fails with "Invalid rewrite argument", and the
> warning that `hf` is unused shows the proof no longer looks at surjectivity). Please restore the
> equation under this name. If the inequality is worth having, add it as its own lemma under its
> own name, with `[FiniteDimensional K W]`, so that both statements are available and no caller
> changes meaning.

**Why the PR description did not help.** "No `sorry`, standard axioms only, and the lemma builds"
is true, and so is the inequality. A build checks that the proof proves the statement; it says
nothing about whether the statement is the one the callers rely on. A pull request that keeps a
name and changes its meaning is the change a reviewer reads most carefully, because the callers
it breaks are in other files.
