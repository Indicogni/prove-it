<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 46 · Mathlib in depth

Four hints for every exercise, the review, the AI item, the mixed item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the layer of the area (folder, definitions and structures, API, bridge) or the standard (name, docstring, linter, deprecation) the step needs, and the recipe that uses it.
- **Hint 3** gives the first line or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

Each lesson also has a "check your explanation" section: a good answer and a weak answer to the three EXPLAIN IT prompts in `NOTES.md`, and why the weak one is weak. Each gate has a rubric for its paper item. You grade your own notes; nobody else does. Write yours before you read these.

## 46-01 · Entering an unfamiliar Mathlib area

### 46-01-ex1 hint 1

Show that the word `1010` lies in the kernel of the parity check: that the check sends it to 0.

### 46-01-ex1 hint 2

This is the API layer of the area. `decide` needs a `Decidable` instance and finds none for membership in a kernel, a subspace. Find the lemma that says what `∈ LinearMap.ker` means (the naming convention lets you guess it: `mem` for membership, then the definition's name), rewrite the goal with it, and you have an equation between two values of `ZMod 2`, which has two elements: `decide` computes both sides.

### 46-01-ex1 hint 3

The key lemma is `LinearMap.mem_ker`: `rw [LinearMap.mem_ker]` is the first line, `decide` the second. `simp [parity]` in place of `decide` stops at a goal about `1 + 1` (`demos/DecideKernelMembership.lean` pins it): simp does not know that 1 + 1 is 0 in `ZMod 2`.

### 46-01-ex1 hint 4

The full solution is in `math/solutions/chapters/46-mathlib-in-depth/exercises/01-ex1-a-codeword-of-the-parity-check/`.

### 46-01-ex2 hint 1

Suppose `f` is onto and reach a contradiction by counting dimensions: what would rank–nullity say about the dimensions of `ℚ × ℚ`, the range and the kernel?

### 46-01-ex2 hint 2

Recipe: `intro` the surjectivity, bring rank–nullity for `f` into the context with `have`, turn "onto" into "the range is everything" with the bridge lemma of lesson 46-01, then turn every dimension you know into a number and finish with `omega`. The one new step is the dimension of a product space: search for a lemma whose conclusion is `finrank R (M × M')` (Loogle, the documentation's name search, or `exact?` in a scratch file, lesson 30-03).

### 46-01-ex2 hint 3

`have h := LinearMap.finrank_range_add_finrank_ker f`, then `rw [LinearMap.range_eq_top.mpr hs, finrank_top] at h`. The product lemma is `Module.finrank_prod`; with `Module.finrank_self` for each copy of `ℚ`, `simp only [Module.finrank_prod, Module.finrank_self] at h` turns `h` into numbers, and `omega` finishes.

### 46-01-ex2 hint 4

The full solution is in `math/solutions/chapters/46-mathlib-in-depth/exercises/01-ex2-no-map-onto-a-bigger-space/`.

### 46-01-ex3 hint 1

Prove that the derivative of x² + 3x at a is 2a + 3, in Mathlib's language: `HasDerivAt f f' a`.

### 46-01-ex3 hint 2

Ask the four questions. Folder: the imports name it, `Mathlib/Analysis/Calculus/Deriv/`. The definition that carries the idea: the predicate `HasDerivAt` (in analysis the carrier is often a predicate, not a structure). API: a lemma for the derivative of `x ^ n` and one for the identity function. Bridges: lemmas that combine derivatives, `HasDerivAt.const_mul` and `HasDerivAt.add`. Build the derivative of the sum from the pieces, then make its shape match the goal.

### 46-01-ex3 hint 3

`have h1 := hasDerivAt_pow 2 a` and `have h2 := (hasDerivAt_id a).const_mul 3`; their sum is `have h3 := h1.add h2`. Read `h3` in the Infoview: its derivative still has the general shape of `hasDerivAt_pow` (a cast of `2`, the exponent `2 - 1`) and the factor that `hasDerivAt_id` contributes, and its function is a sum of two functions, `f + g`. `simp at h3` cleans the numbers; then `exact h3` closes the goal, because `exact` may unfold definitions such as `+` on functions to match the goal: `f + g` is `fun x => f x + g x`. `simpa using h3` fails, because its final match unfolds only reducible definitions and so does not see that; `simpa [Pi.add_def] using h3`, which rewrites `f + g` first, closes it too (`demos/DerivPowShape.lean` pins the messages and both routes).

### 46-01-ex3 hint 4

The full solution is in `math/solutions/chapters/46-mathlib-in-depth/exercises/01-ex3-a-second-area/`.

### 46-01-st hint 1

Read the hypothesis `h` of `finrank_ker_parity` before and after each anchored step, with `./prove goals …@p1` to `@p4` or the editor's Infoview.

### 46-01-st hint 2

Step `p2` uses a bridge lemma: what does "the range of an onto map" become? Step `p3` uses the API and bridge lemmas for dimensions: after which step does `h` hold numerals? For question 3, read the second line of the error in `demos/MissingFieldInstance.lean`.

### 46-01-st hint 3

`range_eq_top` says the range is `⊤`. The numerals 1 and 4 appear in `h` after one step only. The missing instance is a `HasRankNullity` instance for `ZMod 2`.

### 46-01-st hint 4

The protected answers are in `math/solutions/chapters/46-mathlib-in-depth/exercises/01-st-read-the-dimension-count/ANSWERS.toml`, with an explanation in `EXPLAIN.md` beside it.

### 46-01 check your explanation
**A good answer, for 46-01-ex2 (no map onto a bigger space):**

- *What I proved, and why the statement says what I meant:* "No linear map from pairs of rationals reaches every triple. The statement says `¬ Function.Surjective f` for an arbitrary linear `f : ℚ × ℚ →ₗ[ℚ] ℚ × ℚ × ℚ`, which is exactly 'f is not onto', for every such f."
- *Which hypothesis or definition, if changed, breaks it:* "Swap the two spaces and the claim is false: the map `(x, y, z) ↦ (x, y)` from triples onto pairs is onto. The count needs the source to be finite-dimensional, `[Module.Finite K V]`, which instance search supplies for `ℚ × ℚ`; over a source with no finite basis, `finrank` would be the junk value 0 and say nothing. It needs `Module.finrank_prod` to read the dimension of a product as a sum."
- *What this proof does not establish:* "It names no triple that `f` misses; it only shows one exists. It rests on Mathlib's rank–nullity, which Lean's checker checked and I did not read."

**A weak answer:** "I proved no map is surjective, using rank–nullity."

**Why it is weak:** it drops the dimensions that carry the proof (no map from pairs onto triples; maps from triples onto pairs exist), and it does not say which change makes the claim false, so the second prompt is unanswered.

## 46-02 · Your first Mathlib PR

### 46-02-ex1 hint 1

The library now calls the parity check `parityCheck`. Files written earlier say `parity`, and they must keep compiling, with Lean telling their authors the new name at each use. `parity` must also be the same linear map as before.

### 46-02-ex1 hint 2
This is a deprecated alias, as in `demos/DeprecatedAlias.lean`, for a definition instead of a theorem: the old name, defined as the new one, with the attribute that names the replacement and a date. In the definition form this course grades, `docBlame` asks for a docstring on the old name too; Mathlib's `alias` form writes one by itself (`demos/AliasForm.lean` pins `#lint` passing on it).

### 46-02-ex1 hint 3
The body is `parityCheck`. Above `def parity`, from the top: a docstring `/-- … -/` saying what it is and which name to use, then `@[deprecated parityCheck (since := "2026-12-08")]`, the date of the rename.

### 46-02-ex1 hint 4
The full solution is `math/solutions/chapters/46-mathlib-in-depth/exercises/02-ex1-keep-the-old-name/KeepTheOldName.lean`; the hidden downstream check is `Hidden.lean` beside it.

### 46-02-ex2 hint 1
Two things are owed. A proof: the vectors that `diffs` sends to zero, the constant vectors, form a space of dimension 1. And the standard: `#lint` must find nothing in the file.

### 46-02-ex2 hint 2
The proof counts dimensions with rank–nullity, used as a tool, as `finrank_ker_pairSums` does for the pair-sums map in `math/chapters/46-mathlib-in-depth/examples/PairSums.lean`: the range plus the kernel is the source, and `diffs_surjective` tells you the range. For the standard, let the linters tell you: run `./prove check 46-02-ex2` once your proof is in and read the hidden `#lint` report, or add a `#lint` line at the end of the file in your editor (remove it before you check).

### 46-02-ex2 hint 3
The route is the one of lesson 46-01's worked counts: rank–nullity for `diffs` as a hypothesis, then the bridge that turns "onto" into "the range is everything", then the API lemmas that turn each dimension into a numeral, then arithmetic. For `s1`, read the block `docBlame` reports and answer it above `def diffs`.

### 46-02-ex2 hint 4
The full solution is `math/solutions/chapters/46-mathlib-in-depth/exercises/02-ex2-ready-for-review/DiffsApi.lean`.

### 46-02-st hint 1
Questions 1 to 7 are answered by a pinned output: the `#lint` report at the end of `demos/LintReport.lean`, the warning above the attribute in `demos/DeprecatedWrongTarget.lean`, and the two `#eval` results in `demos/PrTitle.lean`. Read them; do not guess from the lesson. Question 8 is a naming question, answered from lesson 46-02's naming section.

### 46-02-st hint 2
A lint report is a list of blocks. Each starts with "The `<linter>` linter reports:" and lists the declarations it found after `#check`. For questions 2 and 3, ask of each block whether it is about how a name is spelled or about something the declaration lacks.

### 46-02-st hint 3
Question 1 names a theorem with an instance argument. In `DeprecatedWrongTarget`, Lean prints the type of the declaration the attribute names and the type of the old name: the right target has the old name's type. Lean's hint ends with an `[apply]` line. For question 8, `finrank_ker_pairSums` names `finrank ℚ (LinearMap.ker pairSums) = 1`.

### 46-02-st hint 4
The protected answers are `math/solutions/chapters/46-mathlib-in-depth/exercises/02-st-read-the-lint-report/ANSWERS.toml`, with a model answer in `EXPLAIN.md` beside it.

### 46-02 check your explanation
**A good answer, for 46-02-ex2 (ready for review):**

- *What I proved, and why the statement says what I meant:* "The vectors `(x, y, z)` with `x − y = 0` and `y − z = 0` form a space of dimension 1: the constant vectors, a line. `finrank ℚ (LinearMap.ker diffs) = 1` says exactly that, because `finrank` is the dimension and `ker` is the set sent to zero; ℚ³ is finite-dimensional, so `finrank` is not the junk value 0 here."
- *Which hypothesis or definition, if changed, breaks it:* "Rank–nullity needs a finite-dimensional source, `[Module.Finite ℚ (Fin 3 → ℚ)]`; nobody wrote it, instance search found it (the `#synth` fold of lesson 46-01 shows the instance). The count needs `diffs_surjective`, which `LinearMap.range_eq_top` turns into 'the range is everything': a map whose range is smaller, such as `(x, y, z) ↦ (x − y, x − y)`, has a kernel of dimension 2. Changing the formula also breaks the locked `diffs_apply`."
- *What this proof does not establish:* "That a clean `#lint` makes the file ready: the linters found nothing, but nobody has asked whether the result is in Mathlib already or belongs there at all. The proof rests on Mathlib's rank–nullity, checked by Lean's checker, and the standard axioms."

**A weak answer:** "I added a docstring and the linter passed, so the file is correct."

**Why it is weak:** it reads a clean `#lint` as correctness. Lean's checker checked the proof; `#lint` checked names, documentation and arguments. The answer says neither what the theorem states nor what it rests on.

## Review, AI item, mixed item and gate

### 46-review hint 1

The pull request kept the lemma's name and changed what it states. Before you read the proof, put the old statement (`REVIEW.md`, step 2) and the new one side by side and read each aloud. Then read the two messages the check prints: what does each one say about the new statement?

### 46-review hint 2

A generalization has to give back the statement it replaces wherever the old hypotheses hold. For a surjective map, an inequality `a ≤ b` does not give `b = a`. The warning that `hf` is never referenced says the new proof does not use surjectivity at all; the equation needs it, because surjectivity is what makes the range the whole target (the bridge lemma `LinearMap.range_eq_top` of lesson 46-01).

### 46-review hint 3

Restore the header of `REVIEW.md` step 2 (no `[FiniteDimensional K W]`), then start from rank–nullity, as the teammate did: `have h := LinearMap.finrank_range_add_finrank_ker f`. Rewrite the range in `h` with `LinearMap.range_eq_top.mpr hf` and then `finrank_top`, and let `omega` finish.

### 46-review hint 4

The fixed file and the model review comment are in `math/solutions/chapters/46-mathlib-in-depth/review/` (`SurjectionApi.lean` and `REVIEW-ANSWER.md`).

### 46-ai1 hint 1

The assistant made two claims: the new name is the conventional one, and `#lint` passes. Check each with a tool before you decide; both can be true. Then ask a third question the message never answers: who else used the old name?

### 46-ai1 hint 2

A linter reads the file in front of it. None of them knows which names other files use, so a rename can pass every linter and still break a caller. Lesson 46-02's way to rename a public lemma keeps the old name as a deprecated alias: callers keep compiling, with a warning that names the new lemma.

### 46-ai1 hint 3

In region `g1`, state the old lemma again under its old name, `theorem coordSum__apply (v : Fin 3 → ℚ) : coordSum v = v 0 + v 1 + v 2 :=`, prove it with `coordSum_apply v`, and put `@[deprecated coordSum_apply (since := "2026-12-08")]` on the line above it. The alias must keep the old spelling, double underscore included, so Mathlib's `nameCheck` style linter warns about it once more; that warning is expected and is not graded (the old name is what callers wrote, and it leaves with the alias).

### 46-ai1 hint 4

The verdict with its evidence is `math/solutions/chapters/46-mathlib-in-depth/ai/1-pr-autofix/ANSWER.md`; the repaired file is `CoordSum.lean` beside it. Its alias keeps the old spelling, so the `nameCheck` warning about the double underscore is expected there.

### 46-mx hint 1

Count the words of three letters modulo p whose letters add up to 0, first as a dimension, then as a number of words.

### 46-mx hint 2

The sum of the letters is a linear map onto `ZMod p`. Rank–nullity and the bridge lemmas give the dimension of its kernel, as in lesson 46-01's parity check. A finite space of dimension d over a field with q elements has q ^ d elements: look for a lemma about `Nat.card` and `finrank`. The prime hypothesis is what makes `ZMod p` a field; the count itself holds for every modulus (two letters free, the third forced), but this dimension argument needs a field.

### 46-mx hint 3

In the helpers region, prove that `sum3 p` is onto with the word `![b, 0, 0]`. For the dimension, the target `ZMod p` is a space over itself, of dimension 1: that is `Module.finrank_self`, as in `examples/ParityKernel.lean` for `ZMod 2`. For the count, `rw [Module.natCard_eq_pow_finrank (K := ZMod p), finrank_ker_sum3, Nat.card_zmod]`; `(K := ZMod p)` names the lemma's field, as `examples/ParityKernel.lean` does for `ZMod 2`.

### 46-mx hint 4

The full solution is in `math/solutions/chapters/46-mathlib-in-depth/exercises/mx-codewords-mod-p/`.

### 46-gate hint 1

Four requests, four kinds of fix. Make a list before you prove anything: which request is about text a reader sees (a docstring), which about names other files use (the old name `kerDim`), which about statements (rank–nullity and the three lemmas), and which about what a tool reports (`#lint`). Part B is about names only: no proof is needed there.

### 46-gate hint 2

Proofs: each is a short count of dimensions, with Mathlib's rank–nullity as the tool and the bridge and API lemmas of lesson 46-01 around it; `nullity` unfolds to `finrank K (LinearMap.ker f)` by `rw [nullity]`. The old name: lesson 46-02's deprecated alias, in the definition form of exercise 46-02-ex1 (a docstring, the attribute with the README's date, the body on the line below the header). Names: read each statement left to right and use the words of lesson 46-02's naming section (`le`, `comp`, `pos`, `iff`).

### 46-gate hint 3

`finrank_range_add_nullity` is `LinearMap.finrank_range_add_finrank_ker f`. For `nullity_eq_zero_iff`, `rw [nullity, Submodule.finrank_eq_zero, LinearMap.ker_eq_bot]`. For `nullity_pos_of_finrank_lt`, `have` rank–nullity and `Submodule.finrank_le (LinearMap.range f)`, then `omega`. For `nullity_zero`, `LinearMap.ker_zero` turns the kernel of the zero map into `⊤`. `kerDim`'s body is `nullity f`, under `@[deprecated nullity (since := "2026-12-08")]`.

### 46-gate hint 4

The reference solution and the protected answers are in `math/solutions/chapters/46-mathlib-in-depth/gate/` (`NullityApi.lean` and `ANSWERS.toml`).

### 46-gate-twin hint 1

The same four requests as the gate, on a different file. List them first: the docstring, the old name `gaussSum` kept as a deprecated alias, the proofs, and a clean `#lint`. Part B asks for names only.

### 46-gate-twin hint 2

`triangle_succ` splits the last term off the sum (lesson 34-02's `Finset.sum_range_succ`). `two_mul_triangle` is an induction on `n` that uses `triangle_succ` in the step. `triangle_eq_choose` needs Mathlib's formula for choosing two and `two_mul_triangle`; `omega` handles division by a numeral, but it does not multiply two unknowns (lesson 07-05): it reads a product such as `n * (n + 1)` as one opaque term, so write both products in the same order first. `card_powersetCard_two_range` is the combinatorics area's main counting theorem used as a tool: search for the number of subsets of a given size.

### 46-gate-twin hint 3

`triangle_succ`: `rw [triangle, Finset.sum_range_succ, ← triangle]`. `two_mul_triangle`: `induction n with`, `rfl` for zero, and in the step `rw [triangle_succ, mul_add, ih]` then `ring`. `triangle_eq_choose`: `rw [Nat.choose_two_right, Nat.add_sub_cancel, Nat.mul_comm, ← two_mul_triangle]`, then `omega`. `card_powersetCard_two_range`: `rw [Finset.card_powersetCard, Finset.card_range, triangle_eq_choose]`. `gaussSum`'s body is `triangle n`, under `@[deprecated triangle (since := "2026-12-08")]`.

### 46-gate-twin hint 4

The reference solution and the protected answers are in `math/solutions/chapters/46-mathlib-in-depth/gate/twin/` (`TriangleApi.lean` and `ANSWERS.toml`).

### 46-gate paper rubric

Score each question 0, 1 or 2; 6 of 8 is a pass.

1. **The proof.** 2 points if it says that the kernel lives in `V` and the range in `W`, quotes rank–nullity once as `dim (range f) + dim (ker f) = dim V` for finite-dimensional `V`, bounds `dim (range f) ≤ dim W` because the range is a subspace of the finite-dimensional `W`, concludes `dim (ker f) ≥ dim V − dim W > 0`, and says that a subspace of positive dimension has a basis vector, which is nonzero. 1 point if one of these steps is asserted without its reason. 0 if it re-proves rank–nullity or adds dimensions of the kernel and range to `dim W`.
2. **The hypotheses.** 2 points if each hypothesis is placed (`V` finite: rank–nullity; `W` finite: the bound on the range; `dim W < dim V`: positivity) and the answer says that for an infinite-dimensional `W` the textbook hypothesis never holds, so the textbook theorem is silent there, while Lean's `finrank K W` is the junk value `0`: then `finrank K W < finrank K V` holds whenever `V` is not zero, and an injective map, such as the inclusion of a line into an infinite-dimensional space, has nullity `0`, so the Lean statement without `[FiniteDimensional K W]` would be false. 1 point for the placements without the junk-value argument.
3. **A map the lessons did not solve.** 2 points for a nonzero multiple of `(−2, 1, 1)` with the check `−2 + 2 · 1 = 0` and `1 − 1 = 0`, and the remark that every vector `g` sends to zero is a multiple of it (from `y − z = 0` and `x + 2y = 0`: `z = y` and `x = −2y`). 1 point for a correct vector with its check but without the remark, or for the remark without the check.
4. **What it does not say.** 2 points if the answer says that the proof is a count of dimensions and names no vector, and that for a map from `ℚ³` to `ℚ³` the hypothesis fails, so the claim says nothing (the identity is injective; the zero map is not). 1 point for one of the two.

### 46-gate-twin paper rubric

Score each question 0, 1 or 2; 4 of 6 is a pass.

1. **The proof.** 2 points if the base case is `2 · T(0) = 0 = 0 · 1`, the step assumes `2 · T(n) = n(n + 1)` and proves `2 · T(n + 1) = (n + 1)(n + 2)`, uses `T(n + 1) = T(n) + (n + 1)`, and finishes with `2 · T(n + 1) = n(n + 1) + 2(n + 1) = (n + 1)(n + 2)`. 1 point if one of these is missing or the algebra is asserted without the line. 0 if the step uses the statement for `n + 1`.
2. **Why multiply by 2.** 2 points if the answer says that `n(n + 1) / 2` with rounding down equals `T(n)` only because `n(n + 1)` is even, a fact the divided form needs first (one of `n`, `n + 1` is even), while the multiplied form needs no division at all. 1 point for "division rounds down" without the evenness fact.
3. **The old name.** 2 points if the answer says that other files use `gaussSum`, so deleting it breaks them while the deprecated alias keeps them compiling with a warning that names `triangle`; and that Mathlib removes deprecated declarations after a period (its `#clear_deprecations` command and its monthly `remove_deprecated_decls` workflow exist for that), so downstream code must move to the new name. 1 point for one of the two.
