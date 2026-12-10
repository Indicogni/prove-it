<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 46 · Mathlib in depth

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the proof states and the exercises. Each section gives the idea from first principles, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## The chapter on one card

| Lesson | The idea in one sentence | The Lean form | The library facts or commands | The misreading to avoid |
|---|---|---|---|---|
| 46-01 | Enter an area by asking four questions in order (where it lives, which definition or structure carries the idea, which lemmas say what the definitions mean, which lemmas connect them to what you have) and stop when your goal closes. | `f : V →ₗ[K] W`, `LinearMap.ker f`, `Module.finrank K V` | `LinearMap.mem_ker`, `LinearMap.ker_eq_bot`, `LinearMap.finrank_range_add_finrank_ker`, `Module.finrank_fin_fun`; `#min_imports in` | you must read the whole area first |
| 46-02 | A contribution meets Mathlib's standard when its names follow the convention, its definitions have docstrings, `#lint` passes, and every renamed merged name keeps a dated deprecated alias; then reviewers read it. | `/-- … -/` above a definition; `@[deprecated new (since := "…")]` on the old name | `#lint`, `linter.mathlibStandardSet`, Mathlib's PR title check | a green build means the PR is ready |

## 46-01 · Entering an unfamiliar Mathlib area

**The idea.** You enter an area of Mathlib by asking four questions in order and stopping as soon as your goal closes. *Folder*: which folder and file hold it (go-to-definition on a name opens its file; `#min_imports in` prints a smallest set of imports that make a declaration compile, and each lemma's file is one of them or is imported by one of them). *Definitions and structures*: which definition or structure carries the idea (for linear algebra, `Module K V` and `V →ₗ[K] W`, a function with two proof fields; in analysis, often a predicate such as `HasDerivAt`). *API lemmas*: what the definitions mean (`LinearMap.mem_ker`: `v ∈ LinearMap.ker f ↔ f v = 0`). *Bridge lemmas*: how the area connects to what you have (`LinearMap.ker_eq_bot` to injective, `LinearMap.range_eq_top` to onto, `Module.finrank_fin_fun` to numbers). A goal closes only once you hold lemmas; a search hit (`exact?`, Loogle) can supply one at any point. The main theorem, rank–nullity (`LinearMap.finrank_range_add_finrank_ker`), is a tool you apply, never re-prove.

**Two dimensions.** `Module.rank` is a cardinal, a size that may be infinite (ℵ₀ is the size of 0, 1, 2, …), and its rank–nullity holds for every space. `Module.finrank` is a natural number: the rank when it is finite, the junk value 0 otherwise; the polynomials `ℚ[X]` have rank ℵ₀ and `finrank` 0 (`demos/JunkFinrank.lean`). Its rank–nullity needs `[Module.Finite K V]` (also written `FiniteDimensional K V`), and in exchange it gives numbers `omega` can count with.

**A worked example.** The pair-sums map (x, y, z) ↦ (x + y, y + z) from ℚ³ to ℚ² (`examples/PairSums.lean`). Its kernel is every multiple of (1, −1, 1); `rw [LinearMap.mem_ker]` turns membership into a computation. Its dimension needs no vector: the map is onto, so `range_eq_top` makes the range `⊤`, `finrank_top` and `finrank_fin_fun` turn dimensions into numerals, and `omega` finishes. The parity check on four-bit words runs the same count over `ZMod 2` and gets dimension 3, so 2 ^ 3 words pass (`examples/ParityKernel.lean`).

**Real mistakes, with Lean's messages.** Stating rank–nullity for every space and citing the `finrank` lemma: Lean cannot supply the finiteness it asks for.

```text
error: failed to synthesize instance of type class
  Module.Finite K V
```

Applying rank–nullity over `ZMod 2` in a file that imports only `Mathlib.Data.ZMod.Basic`: there `ZMod 2` is only a ring. The field instance lives in `Mathlib.Algebra.Field.ZMod`; import it.

```text
error: failed to synthesize instance of type class
  HasRankNullity.{0, 0} (ZMod 2)
```

`decide` on kernel membership fails the same way: it needs a `Decidable` instance, and Mathlib registers none for membership in a kernel (`demos/DecideKernelMembership.lean`). Rewrite with `LinearMap.mem_ker` first.

```text
error: failed to synthesize
  Decidable (![1, 0, 1, 0] ∈ parity.ker)
```

A name from older material, `FiniteDimensional.finrank`, is an unknown constant on this pin: the function is `Module.finrank`, while the class `FiniteDimensional` stayed.

**Two kernels.** `LinearMap.ker f` is a subspace; Lean's kernel is its proof checker. The chapter writes "Lean's checker" for the second.

**For readers who program.** An area is a package: the folder is its module tree, the classes its interfaces (`Module K V` is an interface, an instance its implementation, found by search), the API lemmas its documented methods, the bridges its adapters. A missing import is a missing implementation, which is why the error names the class.

**More from the lesson.** Look for the consequence before you combine the main theorem with bridges: `exact?` names `LinearMap.ker_ne_bot_of_finrank_lt`, the hook theorem for every pair of dimensions (`demos/FindTheName.lean`). Read a found file in passes: module docstring, definitions, then only the results your goal touches; a section may state its assumptions once in a `variable` line, so read those lines or trust the `#check` card.

*Semilinear maps.* The cards say `M →ₛₗ[τ₁₂] M₂`. `#print LinearMap` (pinned in `demos/HierarchyCards.lean`) shows the general structure: a function, `map_add'`, and `map_smul'`, which turns scaling by `m` on one side into scaling by `σ m` on the other, where `σ` is a ring homomorphism. Such a map is *semilinear*. With `σ` the identity that is linearity, and `V →ₗ[K] W` is notation for that case, so one family of lemmas covers your maps and also conjugate-linear maps of complex spaces (`σ` is complex conjugation).

*`HasRankNullity`.* The class "rank–nullity holds over the ring `R`" makes it a property of the ring, proved once for every ring that has it. Its docstring in `Mathlib/LinearAlgebra/Dimension/RankNullity.lean` gives two clauses: every module has a linearly independent subset whose cardinality is its rank, and `rank (M ⧸ N) + rank N = rank M` for every submodule `N`. Division rings get it in `Mathlib/LinearAlgebra/Dimension/DivisionRing.lean`, commutative domains in `…/Localization.lean`: beyond the fields of an undergraduate course.

*`Pi.single`.* `Pi.single i b` is the vector with `b` at entry `i` and 0 elsewhere; `46-mx` writes words that way, because the chapter's checker refuses `![…]` in your code. Its two simp facts, pinned in `demos/ApiCards.lean`: `Pi.single_eq_same` (at its own entry it is `b`) and `Pi.single_eq_of_ne` (at any other entry it is 0).

**Read more.** [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), the chapter "Linear algebra"; the [Mathlib documentation](https://leanprover-community.github.io/mathlib4_docs/) pages of `Mathlib.Algebra.Module.Submodule.Ker` and `Mathlib.LinearAlgebra.FiniteDimensional.Lemmas` (current Mathlib; the course pins its own version).

## 46-02 · Your first Mathlib PR

**The idea.** A contribution to Mathlib is a change you propose from your own copy of the repository (a **fork**), on a line of work of its own (a **branch**), as a **pull request** that other people must accept. A green build is where that process starts. At the course's pin, a PR from a fork is built, linted and tested by the workflow `build_fork.yml`; its title is checked (`kind(scope): subject`); reviewers comment and the author answers with new commits; a maintainer approves; the bot bors builds it again with other approved PRs and merges it as one squashed commit. Before that, the file must meet Mathlib's standard: names from the naming convention (snake_case theorems that describe their conclusion, lowerCamelCase definitions), a docstring `/-- … -/` on every definition, a module docstring `/-! … -/` at the top of the file, a clean `#lint`, imports kept to what the file needs, and a dated deprecated alias for every merged name it renames. A name is public once it is merged into the main branch, because downstream projects pin commits of it; rename freely only the names your own unmerged PR introduced.

**Two kinds of linter.** Declaration linters read finished declarations; `#lint` runs the default set on the current file, and Mathlib runs them on itself through its lint driver, `batteries/runLinter`. Mathlib's other linters warn while a file compiles; a few are on by default (`concreteInstances`, `nameCheck`), and `set_option linter.mathlibStandardSet true` switches on the rest. Neither kind re-checks a proof (Lean's checker did that), and neither knows which files use your names.

**For readers who program.** This is code review with a long memory: a lemma name, once merged, is a public interface, and renaming it is a breaking change unless the old symbol stays, deprecated, for a while.

**For readers who write proofs.** The referee no longer checks correctness; Lean's checker has. The referee still reads the proofs for robustness, speed and length, and reviews the rest: is the result new, is it stated in the right generality, is it filed where its neighbours are, do the names say what the statements say.

**Worked example.** The pair-sums contribution of `demos/LintReport.lean` builds, and `#lint` reports a definition named with an underscore (`defsWithUnderscore`), a definition with no docstring (`docBlame`), and a theorem that asks for an instance it never uses (`unusedArguments`). `demos/LintClean.lean` answers each one; `examples/PairSumsContribution.lean` adds a module docstring that lists its main definition and results.

**Real mistakes.** First, renaming a merged lemma without an alias. Every downstream file breaks (`demos/DownstreamBreaks.lean`):

```text
error: Unknown identifier `pairSums_ker_dim`
```

The lemma is not gone, only its name. Keep the old name as a theorem with the same statement, proved by the new one, under `@[deprecated new (since := "…")]` (`demos/DeprecatedAlias.lean`). Second, an alias without a date (Lean's warning and `deprecatedNoSince`, `demos/DeprecatedNoSince.lean`) or aimed at the wrong replacement: Lean warns that the updated constant has a different type (`demos/DeprecatedWrongTarget.lean`). Third, reading a clean `#lint` as "ready": a reviewer still asks whether the lemma already exists and whether it belongs in that file at that generality.

**Read more.** Mathlib's guides: [how to contribute](https://mathlib.org/contribute/how-to-contribute.html), the [naming convention](https://mathlib.org/contribute/naming.html), the [style guide](https://mathlib.org/contribute/style.html), the [documentation style](https://mathlib.org/contribute/doc.html) and the [pull request review guide](https://mathlib.org/contribute/pr-review.html). At the course's pin: [`lakefile.lean`](https://github.com/leanprover-community/mathlib4/blob/v4.36.0/lakefile.lean), [`bors.toml`](https://github.com/leanprover-community/mathlib4/blob/v4.36.0/bors.toml) and [`docs/workflows.md`](https://github.com/leanprover-community/mathlib4/blob/v4.36.0/docs/workflows.md).
