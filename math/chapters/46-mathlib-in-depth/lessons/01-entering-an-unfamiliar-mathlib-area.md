---
id: 46-01
title: Entering an unfamiliar Mathlib area
minutes: 45
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: ["→ₗ[K]", "![a, b, c]", "↥", LinearMap, Module, Module.finrank, FiniteDimensional, Submodule, LinearMap.ker, LinearMap.range, LinearMap.mem_ker, LinearMap.mem_range, LinearMap.map_add, LinearMap.map_smul, LinearMap.ker_eq_bot, LinearMap.range_eq_top, LinearMap.finrank_range_add_finrank_ker, Module.finrank_fin_fun, Module.finrank_self, Submodule.finrank_le, finrank_top, finrank_bot]
requires: []
lens: both
lab: proof-theater
lab_model: 46-mathlib-in-depth/examples/NoInjection
figures: [I4605, I160, I4603, I4601]
recall: [36-03-a, 30-03-a, 36-02-a]
skills: [search, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. The kernel of a homomorphism and where it lives ({{lesson 36-03}}): today the same idea returns for linear maps, and the question "does it live in the source or in the target?" decides a whole proof. The search ladder ({{lesson 30-03}}): you climb it again, in a part of Mathlib you have never opened, and REASON shows `exact?` naming a lemma nobody told you about. And `extends` with the hierarchy ({{lesson 36-02}}): a vector space and a linear map are nodes of Mathlib's hierarchy, and knowing which node carries an operation tells you where its lemmas are.

## COMMIT

A *four-bit word* is a string of four bits such as `1010`. The *parity check* adds up the bits of a word, with the rule 1 + 1 = 0 (addition in `ZMod 2`, {{lesson 33-04}}), so it sends a word to 0 exactly when the word has an even number of ones, and to 1 otherwise. {{lesson 36-03}} met the same check on eight-bit words as a homomorphism.

```commit
id: a
kind: number
prompt: There are {{fact 46-mathlib-in-depth/demos/ParityCount#words eval}} four-bit words. How many of them does the parity check send to 0?
answer: {{fact 46-mathlib-in-depth/demos/ParityCount#passing eval}}
band: exact | Right: half of them. REASON counts them without listing a single word.
band: low | Too few. The check sends more than the zero word to 0: every word with an even number of ones passes, `1100` and `1111` among them. If you said 1, you counted only `0000`: the check sends the zero word to 0, but nothing says it sends only that word there. | misc=kernel-only-zero
band: high | More words than exist. You counted arrangements, perhaps the positions of the ones with repeats; each word is one arrangement of four bits, and the passing words are some of the words, never more. | misc=count-arrangements
band: =6 | Those are the words with exactly two ones. `0000` (no ones) and `1111` (four ones) have an even number of ones too, and 1 + 1 + 1 + 1 = 0 here. | misc=even-means-two-ones
band: =7 | You counted the words with two ones and `0000`. `1111` passes too: its four ones sum to 0, two pairs of 1 + 1. | misc=even-means-two-ones
band: =15 | A word with one or three ones sums to 1, so it fails: `1000` and `1110` among them. | misc=every-word-passes
band: =16 | Not every word passes: `1000` has one 1, and its sum is 1. | misc=every-word-passes
band: other | Count the words by their number of ones. A word passes when that number is even: 0, 2 or 4 ones. Count each group and add. | misc=kernel-only-zero
```

The second prediction uses the words of linear algebra. Here they are, from the start, on one example.

*ℚ³* is the set of triples (x, y, z) of rational numbers, added and scaled entry by entry. The *pair-sums map* f sends (x, y, z) to (x + y, y + z), a pair in ℚ². It is *linear*: f (u + v) = f u + f v, and f (c · u) = c · f u for c a rational number. Its *kernel* is the set of vectors it sends to (0, 0). Here is f on four inputs, computed by Lean (`demos/PairSumsTable.lean`, which writes a vector as `![a, b]`):

| Input | f(input) | Sent to (0, 0)? |
|---|---|---|
| (1, −1, 1) | {{fact 46-mathlib-in-depth/demos/PairSumsTable#t1 eval}} | yes |
| 2 · (1, −1, 1) | {{fact 46-mathlib-in-depth/demos/PairSumsTable#t2 eval}} | yes |
| (1, 0, 0) | {{fact 46-mathlib-in-depth/demos/PairSumsTable#t3 eval}} | no |
| (1, 2, 3) | {{fact 46-mathlib-in-depth/demos/PairSumsTable#t4 eval}} | no |

Every multiple c · (1, −1, 1) is in the kernel, because f (c · u) = c · f u = c · (0, 0). The *range* of f is the set of values it reaches: here every pair (a, b), reached from (a, 0, b).

:::figure I4605 caption="What you're looking at: the pair-sums map from ℚ³ to ℚ². In the source, its kernel: the line through 0 and (1, −1, 1), all sent to 0. In the target, its range: all of ℚ²." misread="the kernel holds only the zero vector"

Both are *subspaces*: subsets that contain 0 and are closed under adding and scaling; Mathlib calls a subspace of `V` a `Submodule K V`. A *basis* is a family of vectors (finite, in this lesson) from which every vector is built in exactly one way by scaling and adding; ℚ³ has the basis (1, 0, 0), (0, 1, 0), (0, 0, 1). The *dimension* is the number of vectors in a finite basis: ℚ³ has dimension 3, the kernel of f dimension 1, the range dimension 2. A space is *finite-dimensional* when it has a finite basis.

In Lean, `f : V →ₗ[K] W` is a linear map from `V` to `W` with scalars from `K` (ℚ, say), and `finrank K V` is the dimension of `V`. The *rank–nullity theorem* is the formula dim(range f) + dim(ker f) = dim V for a linear map f from V. For the pair-sums map: 2 + 1 = 3. A teammate writes the formula in Lean, with a Mathlib lemma as the whole proof (`demos/RankNullityNeedsFinite.lean`; `open Module` above it lets the file write `finrank`):

```lean src=math/chapters/46-mathlib-in-depth/demos/RankNullityNeedsFinite.lean
theorem rank_nullity_anywhere {K V W : Type*} [Field K] [AddCommGroup V] [Module K V]
    [AddCommGroup W] [Module K W] (f : V →ₗ[K] W) :
    finrank K (LinearMap.range f) + finrank K (LinearMap.ker f) = finrank K V :=
  LinearMap.finrank_range_add_finrank_ker f
```

```commit
id: b
kind: choice
prompt: A teammate states rank–nullity, `finrank K (range f) + finrank K (ker f) = finrank K V`, for any linear map `f : V →ₗ[K] W` over a field `K`, and proves it with the one-line term `LinearMap.finrank_range_add_finrank_ker f`. What does Lean say?
choice: w | It compiles: Lean reads the statement with the textbook's standing assumptions. | misc=textbook-hypotheses
choice: x | It compiles: for a space with no finite basis, `finrank` quietly returns 0 and the equation still holds. | misc=M56
choice: y | Lean stops: it cannot supply one of the assumptions the lemma asks for. | correct
choice: z | It compiles: instance search supplies the finiteness assumption for every space. | misc=instance-proves-all
feedback: y | Right. Lean found the lemma, and the lemma asks for an instance saying `V` is finite-dimensional that nothing in the statement provides. Without that assumption the statement is false, so no proof can fix it: REASON shows a space where the equation fails.
feedback: w | The statement Lean checks is all there is. A textbook's "let V be finite-dimensional" has to be written into the statement, or into a `variable` line above it in the same file; this file has neither.
feedback: x | `finrank` does return 0 on a space with no finite basis, and then the equation can be false: REASON shows one. Lean never gets that far, because the lemma will not apply until its finiteness assumption is supplied.
feedback: z | Instance search finds only instances that exist. For `Fin 3 → ℚ` there is one; for an arbitrary `V` there is none, and there could be none, because some spaces have no finite basis (REASON shows one).
```

## LAB

:::lab proof-theater model=46-mathlib-in-depth/examples/NoInjection caption="What you're looking at: the chapter's hook theorem proved one tactic at a time, with Lean's own hypotheses at each step. Rank–nullity enters as a hypothesis; three rewrite lines turn dimensions into numbers, one fact per line."
Five readings for this lab: `Fin n → ℚ` is ℚⁿ (an entry for each of 0, …, n − 1); `finrank ℚ X` is the dimension of `X`; `↥S` is the subspace `S` used as a space of its own; `⊥` is the subspace holding only 0; `Function.Injective f` says different inputs give different outputs. Before each step, predict what the new or changed hypothesis says:

1. After `have h1`: rank–nullity for `f`. Which three dimensions appear?
2. After `have h2`: what does it bound, and by what?
3. After `rw [LinearMap.ker_eq_bot.mpr hf] at h1`: injective means the kernel is `⊥`. What does `h1` say now?
4. After `rw [finrank_bot] at h1`: what replaces the dimension of `⊥`?
5. After the next rewrite of `h1`: what number replaces the dimension of `Fin 3 → ℚ`?
6. Why can `omega` finish? It sees one unknown number, an equation and an inequality.

To read the same state in the terminal: `./prove goals math/chapters/46-mathlib-in-depth/examples/NoInjection.lean@s5`.
:::

Then settle the second prediction. From the repository root, run `./prove check math/chapters/46-mathlib-in-depth/demos/RankNullityNeedsFinite.lean`; the demo is expected to fail, so "as expected" is the passing line:

:::expected 46-mathlib-in-depth/demos/RankNullityNeedsFinite

:::reveal a
{{fact 46-mathlib-in-depth/demos/ParityCount#passing eval}} of the {{fact 46-mathlib-in-depth/demos/ParityCount#words eval}} words, as `demos/ParityCount.lean` counts by listing every word. Two of its pinned evaluations:

```lean src=math/chapters/46-mathlib-in-depth/demos/ParityCount.lean
/-- info: 0 -/
#guard_msgs in
#eval parity ![1, 1, 0, 0]

/-- info: 1 -/
#guard_msgs in
#eval parity ![1, 1, 1, 0]
```

`1100` passes and `1110` fails. REASON proves the count for every word at once, as a power of two whose exponent is a dimension.
:::

:::reveal b
"Lean stops: it cannot supply one of the assumptions the lemma asks for." Lean answers:

{{output 46-mathlib-in-depth/demos/RankNullityNeedsFinite}}

`Module.Finite K V` is Mathlib's name for "V is finite-dimensional over K": V has a finite basis. `FiniteDimensional K V`, the name you will also meet, is an abbreviation for it (REASON shows the definition). The same demo's second theorem adds `[FiniteDimensional K V]` to the statement, and the same one-line proof compiles there. REASON explains why Mathlib asks for it on every statement, where your textbook states it once, at the top of the chapter, and then stops repeating it.
:::

## REASON

If you picked "It compiles: for a space with no finite basis, `finrank` quietly returns 0 and the equation still holds", you read Mathlib's dimension as the textbook's:

:::misconception M56 src=math/chapters/46-mathlib-in-depth/demos/JunkFinrank.lean
The textbook's dim and Mathlib's `Module.finrank` are different definitions. `finrank` is a natural number for every space: 0 on a space with no finite basis. So its rank–nullity needs `[Module.Finite K V]`, while `Module.rank`, the cardinal dimension, needs no such hypothesis.
:::

If you picked "standing assumptions": every assumption is in the statement Lean checks, and `#check` shows them all (a file may declare some in a `variable` line above them).

Two kernels: `LinearMap.ker f`, and Lean's kernel, its proof checker, here called "Lean's checker".

### The notation of this lesson

| Symbol | Read | Typed |
|---|---|---|
| `V →ₗ[K] W` | linear map from V to W over K | `\to\_l[K]` |
| `Module.finrank K V` | the dimension of V over K | as written |
| `Module.Finite K V` | V has a finite basis | as written |
| `f.ker`, `f.range` | the kernel and the range of f | as written |
| `⊥`, `⊤` | the least and the greatest subspace | `\bot`, `\top` |
| `↥S` | the subspace S as a type | Lean prints it |
| `⇑f` | the function inside the structure f | Lean prints it |
| `c • v` | the scalar c times the vector v | `\smul` |

`![a, b]` is read-only here: `46-mx` writes `Pi.single i b`, the vector with `b` at entry `i` (CONCEPTS.md).

Under inclusion, `⊥` ("bottom") is the least subspace and `⊤` ("top") the greatest, hence names such as `ker_eq_bot`. The cards' `→ₛₗ[σ]` is a general arrow whose case σ = identity is `→ₗ[K]` (CONCEPTS.md).

### Four questions for an unfamiliar area

A Mathlib *area* is its part about one subject. Do not read one end to end; ask four questions, in order, and stop when your goal closes:

:::figure I160 caption="What you're looking at: four questions from your goal down, each answer feeding the next. A goal closes only with lemmas: at the API or bridge layer, or by a search hit." misread="you must read the whole area first"

1. **Folder.** Which folder, which file?
2. **Definitions and structures.** Which definition or structure carries the idea your goal uses?
3. **API lemmas.** Which lemmas say what the main definitions mean?
4. **Bridge lemmas.** Which lemmas connect the area to what you already have: functions, numbers? The area's main theorem sits here, as a tool.

A folder or a structure says where the lemmas are; only lemmas close goals. REASON asks the four questions for `no_injection`.

### Where it lives

Mathlib's folders follow mathematics: linear algebra sits mainly in `Mathlib/Algebra/Module/` and `Mathlib/LinearAlgebra/`. `#min_imports in`, written before a declaration, prints a smallest set of imports that make the declaration compile, statement and proof (`demos/WhereItLives.lean`):

```lean src=math/chapters/46-mathlib-in-depth/demos/WhereItLives.lean
/-- info: public import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas -/
#guard_msgs (whitespace := lax) in
#min_imports in
theorem dimensions_add_up (f : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ)) :
    finrank ℚ (LinearMap.range f) + finrank ℚ (LinearMap.ker f) = finrank ℚ (Fin 3 → ℚ) :=
  LinearMap.finrank_range_add_finrank_ker f
```

Each lemma's file is a printed module or is imported by one; here the one module printed happens to declare rank–nullity. The reliable route is go-to-definition, or the source link on the name's [documentation](https://leanprover-community.github.io/mathlib4_docs/) page. (`public` is Mathlib's module system; course files write `import`.)

:::fold Write something before opening: you have found the file. What do you read first, and what do you skip?
Read in passes, never line by line: first the *module docstring*, the `/-!` comment at the top (title, main definitions, notation), then the definitions, then only the sections of results your goal touches. At the Mathlib version this course pins, {{version mathlib}}, under `math/.lake/packages/mathlib/`, `Mathlib/Algebra/Module/Submodule/Ker.lean` names `LinearMap.ker` as its main definition.

A section may state its assumptions once, in a `variable` line, and leave them out of each statement below it. From `Mathlib/LinearAlgebra/FiniteDimensional/Lemmas.lean` at the pin, the `variable` line of rank–nullity's section and the theorem's first line ([source](https://github.com/leanprover-community/mathlib4/blob/v4.36.0/Mathlib/LinearAlgebra/FiniteDimensional/Lemmas.lean#L168-L173)):

```text
variable [Ring K] [HasRankNullity.{v} K] [StrongRankCondition K] [AddCommGroup V] [Module K V]
  {V₂ : Type v'} [AddCommGroup V₂] [Module K V₂]
theorem finrank_range_add_finrank_ker [Module.Finite K V] (f : V →ₗ[K] V₂) :
```

The theorem line shows one bracket; the `variable` line supplies the rest. Read a section's `variable` lines, or trust the `#check` card, which shows every assumption.
:::

### Which definition or structure carries the idea

Mathlib builds linear algebra in three layers:

:::figure I4603 caption="What you're looking at: the scalars as nested classes (every field is a division ring, every division ring a ring), the vectors, and the maps and subspaces built on them." misread="a lemma stated for rings does not apply to a field"

`[AddCommGroup V]` gives `V` its addition; `[Module K V]` adds scaling by `K` and the laws linking the two. Mathlib splits them so the same addition can carry several scalar actions. `K` may be any ring; a vector space is the case of a *field* (division, commuting multiplication). A linear map is a structure, like the monoid homomorphism of {{lesson 36-03}}: a function and two proofs (`examples/PairSums.lean`):

```lean src=math/chapters/46-mathlib-in-depth/examples/PairSums.lean
def pairSums : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ) where
  toFun v := ![v 0 + v 1, v 1 + v 2]
  map_add' v w := by
    ext i
    fin_cases i <;> simp <;> ring
  map_smul' c v := by
    ext i
    fin_cases i <;> simp <;> ring
```

`Module.Finite`, commit b's missing assumption, has `FiniteDimensional` as its other name (`demos/HierarchyCards.lean`):

```lean src=math/chapters/46-mathlib-in-depth/demos/HierarchyCards.lean
example (V : Type) [AddCommGroup V] [Module ℚ V] : FiniteDimensional ℚ V = Module.Finite ℚ V :=
  rfl
```

:::fold Write something before opening: nobody in this file wrote that `Fin 3 → ℚ` is a vector space. Who did?
Instance search ({{lesson 36-02}}), from files the import brings in. `#synth` shows what it finds:

```lean src=math/chapters/46-mathlib-in-depth/demos/HierarchyCards.lean
/-- info: Pi.Function.module (Fin 3) ℚ ℚ -/
#guard_msgs (whitespace := lax) in
#synth Module ℚ (Fin 3 → ℚ)

/-- info: FiniteDimensional.finiteDimensional_pi' ℚ fun a => ℚ -/
#guard_msgs (whitespace := lax) in
#synth FiniteDimensional ℚ (Fin 3 → ℚ)
```

The first makes functions into a vector space entry by entry; the second says that space is finite-dimensional.
:::

A file knows only the instances its imports declare, hence the next error.

:::read-the-error 46-mathlib-in-depth/demos/MissingFieldInstance
- Lean reports the error on line {{fact 46-mathlib-in-depth/demos/MissingFieldInstance first_error_line}}, where rank–nullity is applied to the parity check over `ZMod 2`.
- "failed to synthesize instance of type class": instance search found nothing. The next line names what it looked for: `HasRankNullity R`, the class "rank–nullity holds over the ring `R`" (ignore the universe levels `.{0, 0}`).
- The cause: division rings get the class in `Mathlib/LinearAlgebra/Dimension/DivisionRing.lean`, but Lean learns that `ZMod 2` is a field only from `Mathlib/Algebra/Field/ZMod.lean` (with `[Fact (Nat.Prime p)]`, {{lesson 33-05}}). This file imports `Mathlib.Data.ZMod.Basic`, where `ZMod 2` is only a ring.
- The fix: import `Mathlib.Algebra.Field.ZMod`, as `examples/ParityKernel.lean` does, and the same line compiles there.
:::

Here the one instance for `HasRankNullity` is `DivisionRing.hasRankNullity`, so the search needs `DivisionRing (ZMod 2)`. The demo pins Lean's trace of that step; read it from the goal down:

:::instances 46-mathlib-in-depth/demos/MissingFieldInstance caption="What you're looking at: Lean's search for DivisionRing (ZMod 2). Its one candidate needs Field (ZMod 2), which this file has no instance of, so the search fails." misread="Mathlib has no field instance for ZMod 2"

An instance is a standing fact Lean supplies unasked; a file knows only those of what it imports, as a paper may cite only its bibliography.

### What the definitions mean: API lemmas

The pair-sums kernel lives in ℚ³, its range in ℚ² ({{lesson 36-03}}). The API lemma of `LinearMap.ker` is {{name LinearMap.mem_ker}} (`demos/ApiCards.lean`); square brackets list what it needs, the part after the last comma what it gives:

```lean src=math/chapters/46-mathlib-in-depth/demos/ApiCards.lean
/--
info: @LinearMap.mem_ker : ∀ {R : Type u_1} {R₂ : Type u_2} {M : Type u_3} {M₂ : Type u_4} [inst : Semiring R]
  [inst_1 : Semiring R₂] [inst_2 : AddCommMonoid M] [inst_3 : AddCommMonoid M₂] [inst_4 : Module R M]
  [inst_5 : Module R₂ M₂] {τ₁₂ : R →+* R₂} {f : M →ₛₗ[τ₁₂] M₂} {y : M}, y ∈ f.ker ↔ f y = 0
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.mem_ker
```

The naming convention ({{lesson 30-02}}) lets you guess its neighbours {{name LinearMap.mem_range}}, {{name LinearMap.map_add}} and {{name LinearMap.map_smul}}, in the same demo. In use (`examples/PairSums.lean`):

```lean src=math/chapters/46-mathlib-in-depth/examples/PairSums.lean
theorem alternating_mem_ker : ![(1 : ℚ), -1, 1] ∈ LinearMap.ker pairSums := by
  rw [LinearMap.mem_ker] -- @at k1
  ext i -- @at k2
  fin_cases i <;> simp [pairSums] -- @at k3
```

After the rewrite, membership is an equation you can compute:

:::state 46-mathlib-in-depth/examples/PairSums@k1 after

### Bridge lemmas, and the main theorem as a tool

Bridge lemmas connect kernels and ranges to what you had before (`demos/BridgeCards.lean`):

```lean src=math/chapters/46-mathlib-in-depth/demos/BridgeCards.lean
/--
info: @LinearMap.ker_eq_bot : ∀ {R : Type u_1} {R₂ : Type u_2} {M : Type u_3} {M₂ : Type u_4} [inst : Ring R]
  [inst_1 : Ring R₂] [inst_2 : AddCommGroup M] [inst_3 : AddCommGroup M₂] [inst_4 : Module R M] [inst_5 : Module R₂ M₂]
  {τ₁₂ : R →+* R₂} {f : M →ₛₗ[τ₁₂] M₂}, f.ker = ⊥ ↔ Function.Injective ⇑f
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.ker_eq_bot

/--
info: @LinearMap.range_eq_top : ∀ {R : Type u_1} {R₂ : Type u_2} {M : Type u_3} {M₂ : Type u_4} [inst : Semiring R]
  [inst_1 : Semiring R₂] [inst_2 : AddCommMonoid M] [inst_3 : AddCommMonoid M₂] [inst_4 : Module R M]
  [inst_5 : Module R₂ M₂] {τ₁₂ : R →+* R₂} [inst_6 : RingHomSurjective τ₁₂] {f : M →ₛₗ[τ₁₂] M₂},
  f.range = ⊤ ↔ Function.Surjective ⇑f
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.range_eq_top
```

A map is injective ({{lesson 32-03}}) exactly when its kernel is `⊥`, onto exactly when its range is `⊤`.

First ask whether the consequence you need is proved already (I160's search-hit exit). The hook needs the kernel to be other than `⊥`; write that goal and ask `exact?` (`demos/FindTheName.lean`):

```lean src=math/chapters/46-mathlib-in-depth/demos/FindTheName.lean
/--
info: Try this:
  [apply] exact LinearMap.ker_ne_bot_of_finrank_lt h
-/
#guard_msgs (whitespace := lax) in
example (f : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ))
    (h : finrank ℚ (Fin 2 → ℚ) < finrank ℚ (Fin 3 → ℚ)) : LinearMap.ker f ≠ ⊥ := by
  exact?
```

A name found from the goal: `LinearMap.ker_ne_bot_of_finrank_lt`, "a map into a smaller finite-dimensional space has a kernel other than `⊥`". The hook takes the general route, for when no such lemma exists, with five more cards (`demos/ApiCards.lean`):

```lean src=math/chapters/46-mathlib-in-depth/demos/ApiCards.lean
/--
info: finrank_top : ∀ (R : Type u_1) (M : Type u_2) [inst : Semiring R] [inst_1 : AddCommMonoid M] [inst_2 : Module R M],
  Module.finrank R ↥⊤ = Module.finrank R M
-/
#guard_msgs (whitespace := lax) in
#check @finrank_top

/--
info: finrank_bot : ∀ (R : Type u_1) (M : Type u_2) [inst : Semiring R] [inst_1 : AddCommMonoid M] [inst_2 : Module R M]
  [Nontrivial R], Module.finrank R ↥⊥ = 0
-/
#guard_msgs (whitespace := lax) in
#check @finrank_bot

/--
info: @Submodule.finrank_le : ∀ {R : Type u_1} {M : Type u_2} [inst : Semiring R] [inst_1 : AddCommMonoid M]
  [inst_2 : Module R M] [StrongRankCondition R] [Module.Finite R M] (s : Submodule R M),
  Module.finrank R ↥s ≤ Module.finrank R M
-/
#guard_msgs (whitespace := lax) in
#check @Submodule.finrank_le

/--
info: Module.finrank_self : ∀ (R : Type u_1) [inst : Semiring R] [StrongRankCondition R], Module.finrank R R = 1
-/
#guard_msgs (whitespace := lax) in
#check @Module.finrank_self

/--
info: Module.finrank_fin_fun : ∀ (R : Type u_1) [inst : Semiring R] [StrongRankCondition R] {n : ℕ},
  Module.finrank R (Fin n → R) = n
-/
#guard_msgs (whitespace := lax) in
#check @Module.finrank_fin_fun
```

| Card | Reads |
|---|---|
| `finrank_top` | `⊤`, the whole space as a subspace, has the dimension of the space |
| `finrank_bot` | the zero subspace `⊥` has dimension 0 |
| `Submodule.finrank_le` | a subspace of a finite-dimensional space has at most its dimension |
| `Module.finrank_self` | the scalars, as a space over themselves, have dimension 1 |
| `Module.finrank_fin_fun` | `Fin n → R` has dimension n |

`StrongRankCondition R` (fields meet it) says an injective linear map from Rⁿ to Rᵐ forces n ≤ m. The main theorem's proof idea: take a basis of V that starts with a basis of the kernel, then extend it; f sends the kernel's vectors to 0 and the added ones to a basis of the range.

:::figure I4601 caption="What you're looking at: a basis of V chosen to start with a basis of the kernel, then extended. Kernel vectors go to 0; the added ones to a basis of the range, in W." misread="the kernel and the range are two parts of the same space"

Mathlib's card for it, {{name LinearMap.finrank_range_add_finrank_ker}}:

```lean src=math/chapters/46-mathlib-in-depth/demos/BridgeCards.lean
/--
info: @LinearMap.finrank_range_add_finrank_ker : ∀ {K : Type u_1} {V : Type u_2} [inst : Ring K] [HasRankNullity.{u_2, u_1} K]
  [StrongRankCondition K] [inst_3 : AddCommGroup V] [inst_4 : Module K V] {V₂ : Type u_3} [inst_5 : AddCommGroup V₂]
  [inst_6 : Module K V₂] [Module.Finite K V] (f : V →ₗ[K] V₂),
  Module.finrank K ↥f.range + Module.finrank K ↥f.ker = Module.finrank K V
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.finrank_range_add_finrank_ker
```

Its checklist ends with `[Module.Finite K V]`, the item commit b's teammate could not supply. You use the theorem, never re-prove it:

:::two-handed math name="the pair-sums count"
The pair-sums map is onto, so its range, ℚ², has dimension 2; ℚ³ has dimension 3; rank–nullity leaves 3 − 2 = 1 for the kernel, the line through (1, −1, 1) (`finrank_ker_pairSums` in `examples/PairSums.lean`).
:::

:::two-handed code name="the parity count"
The parity check is onto (the word `b000` has parity `b`), so its range, `ZMod 2`, has dimension 1; the words have dimension 4; rank–nullity leaves 4 − 1 = 3 for the kernel, the valid codewords.
:::

In Lean (`examples/ParityKernel.lean`), the parity check is a structure like `pairSums`, whose function adds the four bits:

```lean src=math/chapters/46-mathlib-in-depth/examples/ParityKernel.lean
def parity : (Fin 4 → ZMod 2) →ₗ[ZMod 2] ZMod 2 where
  toFun v := v 0 + v 1 + v 2 + v 3
```

Its count takes the same three steps; `parity_surjective`, proved in the same file, says the check is onto:

```lean src=math/chapters/46-mathlib-in-depth/examples/ParityKernel.lean
theorem finrank_ker_parity : finrank (ZMod 2) (LinearMap.ker parity) = 3 := by
  have h := LinearMap.finrank_range_add_finrank_ker parity -- @at p1
  rw [LinearMap.range_eq_top.mpr parity_surjective] at h -- @at p2
  rw [finrank_top, Module.finrank_self, Module.finrank_fin_fun] at h -- @at p3
  omega -- @at p4
```

The bridge turns the range into `⊤`:

:::state 46-mathlib-in-depth/examples/ParityKernel@p2 after

and three cards turn every dimension but one into a numeral:

:::state 46-mathlib-in-depth/examples/ParityKernel@p3 after

Now commit a, for every word. `Nat.card S` is the number of elements of `S`; a space of dimension d over a finite field `K` has `Nat.card K ^ d` elements, one scalar per basis vector; `ZMod n` has `n`:

```lean src=math/chapters/46-mathlib-in-depth/examples/ParityKernel.lean
/--
info: @Module.natCard_eq_pow_finrank : ∀ {K : Type u_1} {V : Type u_2} [inst : DivisionRing K] [inst_1 : AddCommGroup V]
  [inst_2 : Module K V] [Module.Finite K V], Nat.card V = Nat.card K ^ Module.finrank K V
-/
#guard_msgs (whitespace := lax) in
#check @Module.natCard_eq_pow_finrank

/--
info: Nat.card_zmod : ∀ (n : ℕ), Nat.card (ZMod n) = n
-/
#guard_msgs (whitespace := lax) in
#check @Nat.card_zmod
```

```lean src=math/chapters/46-mathlib-in-depth/examples/ParityKernel.lean
theorem card_ker_parity : Nat.card (LinearMap.ker parity) = 2 ^ 3 := by
  rw [Module.natCard_eq_pow_finrank (K := ZMod 2)] -- @at c1
  rw [finrank_ker_parity, Nat.card_zmod] -- @at c2
```

`#eval` listed every word; the proof lists none.

:::paper
**Claim.** No linear map from ℚ³ to ℚ² is injective. **Proof.** Suppose f is injective. Then its kernel is {0}, of dimension 0, and rank–nullity, dim(range f) + dim(ker f) = 3, gives the range dimension 3. But the range is a subspace of ℚ², of dimension at most 2: a contradiction.
:::

### Why the finiteness hypothesis

Mathlib has two dimensions. A *cardinal* is a size that may be infinite; ℵ₀ (read "aleph-zero") is the size of 0, 1, 2, ….

| Dimension | Its values | Rank–nullity |
|---|---|---|
| `Module.rank` | a cardinal: the size of a basis | holds for every space |
| `Module.finrank` | a natural number: the rank if finite, else 0 | needs a finite basis |

| `rank` | 0 | 3 | ℵ₀ |
|---|---|---|---|
| `finrank` | 0 | 3 | 0 |

For a source of rank ℵ₀ and a map onto ℚ, the `finrank` formula reads 1 + k = 0: false for every k. The cardinal version needs no finiteness (`demos/BridgeCards.lean`):

```lean src=math/chapters/46-mathlib-in-depth/demos/BridgeCards.lean
/--
info: @LinearMap.rank_range_add_rank_ker : ∀ {R : Type u_2} {M M₁ : Type u_1} [inst : Ring R] [inst_1 : AddCommGroup M]
  [inst_2 : AddCommGroup M₁] [inst_3 : Module R M] [inst_4 : Module R M₁] [HasRankNullity.{u_1, u_2} R]
  (f : M →ₗ[R] M₁), Module.rank R ↥f.range + Module.rank R ↥f.ker = Module.rank R M
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.rank_range_add_rank_ker
```

The 0 is a *junk value*, like `x / 0 = 0` in {{lesson 31-04}}. The right level of generality is the most general statement whose hypotheses you can discharge: `omega` cannot use a cardinal; `finrank` costs `[Module.Finite K V]`, which instance search pays for ℚ³.

:::fold Write something before opening: name a space with no finite basis, and a map on it where the `finrank` formula fails.
`ℚ[X]` is the polynomials in one variable x over ℚ: the powers 1, x, x², … are independent, so no finite list builds them all. Mathlib states the junk-value convention, and `Polynomial.not_finite` says exactly that `ℚ[X]` has no finite basis (`demos/JunkFinrank.lean`):

```lean src=math/chapters/46-mathlib-in-depth/demos/JunkFinrank.lean
/--
info: @Module.finrank_of_infinite_dimensional : ∀ {K : Type u_1} {V : Type u_2} [inst : DivisionRing K]
  [inst_1 : AddCommGroup V] [inst_2 : Module K V], ¬FiniteDimensional K V → Module.finrank K V = 0
-/
#guard_msgs (whitespace := lax) in
#check @Module.finrank_of_infinite_dimensional

/--
info: @Polynomial.not_finite : ∀ {R : Type u_1} [inst : Semiring R] [Nontrivial R], ¬Module.Finite R R[X]
-/
#guard_msgs (whitespace := lax) in
#check @Polynomial.not_finite

example : Module.finrank ℚ ℚ[X] = 0 :=
  Module.finrank_of_infinite_dimensional Polynomial.not_finite
```

With 0 for the source, the `finrank` formula breaks. `demos/RankNullityFailsInfinite.lean` takes the map that keeps a polynomial's constant term. `lcoeff ℚ 0` reads the coefficient of x⁰; its card:

```lean src=math/chapters/46-mathlib-in-depth/demos/RankNullityFailsInfinite.lean
/--
info: @Polynomial.lcoeff_apply : ∀ {R : Type u_1} [inst : Semiring R] (n : ℕ) (f : Polynomial R),
  (Polynomial.lcoeff R n) f = f.coeff n
-/
#guard_msgs (whitespace := lax) in
#check @Polynomial.lcoeff_apply
```

```lean src=math/chapters/46-mathlib-in-depth/demos/RankNullityFailsInfinite.lean
noncomputable def constantTerm : ℚ[X] →ₗ[ℚ] ℚ := Polynomial.lcoeff ℚ 0
```

It is onto ℚ (`constantTerm_surjective`: each rational a is the constant term of the constant polynomial a), so its range has dimension 1:

```lean src=math/chapters/46-mathlib-in-depth/demos/RankNullityFailsInfinite.lean
theorem dimensions_do_not_add_up :
    finrank ℚ (LinearMap.range constantTerm) + finrank ℚ (LinearMap.ker constantTerm) ≠
      finrank ℚ ℚ[X] := by
  rw [LinearMap.range_eq_top.mpr constantTerm_surjective, finrank_top, Module.finrank_self,
    Module.finrank_of_infinite_dimensional Polynomial.not_finite]
  omega
```

One plus something is never 0.
:::

:::not-proved
`no_injection` names no vector in the kernel of any map: the proof counts dimensions. It says nothing about other fields or dimensions. It rests on Mathlib's rank–nullity, which Lean's checker verified and you did not read. Axioms: {{fact 46-mathlib-in-depth/examples/NoInjection axioms}}. The parity count is about `Nat.card` of the kernel, not about which words a real device accepts.
:::

:::from-code
A linear map from ℚ³ to ℚ² is a 2×3 matrix. Injective means no collisions, and a linear 3-to-2 encoding always collides (this lesson proves it): it loses information. The parity check is a one-row matrix over bits whose kernel is the set of valid codewords; one flipped bit changes the sum, so a single-bit error is detected. A Mathlib class such as `Module K V` is an interface, and an instance is an implementation, found by search rather than imported by name: `#synth` shows which one Lean picked. A missing import is a missing implementation, so the error names the interface, not the module that would have supplied it.
:::

:::from-math
Mathlib states rank–nullity over any ring with a `HasRankNullity` instance, "rank–nullity holds over this ring", a property proved once per kind of ring: division rings and commutative domains have it, which goes beyond the fields of an undergraduate course. CONCEPTS.md quotes the class's two clauses.
:::

:::deeper
**Older names.** An older tutorial writes `FiniteDimensional.finrank`. `demos/OldName.lean` checks that name on this course's pin, and Lean answers:

{{output 46-mathlib-in-depth/demos/OldName}}

The function `FiniteDimensional.finrank` moved to `Module.finrank`; the class `FiniteDimensional` stayed, as the other name of `Module.Finite`. Older tutorials, forum answers, and assistants trained on older material may suggest the old name; the error tells you to look the name up again on the pin, never to doubt the mathematics. {{lesson 46-02}} shows how Mathlib renames a declaration without breaking the files that use it.
:::

## IN YOUR EDITOR

Open `math/chapters/46-mathlib-in-depth/examples/NoInjection.lean` and put the cursor at the end of the line `rw [LinearMap.ker_eq_bot.mpr hf] at h1`, line {{fact 46-mathlib-in-depth/examples/NoInjection#s4 line}}. The Infoview shows:

:::state 46-mathlib-in-depth/examples/NoInjection@s4 after

`h1` now mentions the dimension of `⊥`, and the next line rewrites it to 0. Delete the `ker_eq_bot` line and predict the error before you read the fold: what does `finrank_bot` look for, and is it in `h1` yet?

:::fold Write something before opening: what does Lean say once the `ker_eq_bot` line is gone?
`demos/RewriteOrder.lean` pins the file with that line deleted:

{{output 46-mathlib-in-depth/demos/RewriteOrder}}

The pattern `finrank ?R ↥⊥` is not in `h1`, which still says `f.ker`. Each rewrite needs the shape the previous step produced: the bridge first, then the API lemma.
:::

Put the line back. To search on your own, as `46-01-ex2` asks: create `math/Scratch.lean` with the line `import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas`, write your goal as an `example` whose proof is `exact?`, read the suggestion in the Infoview, and do not commit the file. Then check this lesson's items from the repository root:

```sh
./prove check 46-01
```

Each exercise reports starter state until you fill its gaps. To check the worked file on its own, run `./prove check math/chapters/46-mathlib-in-depth/examples/NoInjection.lean`. You should see:

:::expected 46-mathlib-in-depth/examples/NoInjection

## PRACTICE

This chapter is on one path, Mastery (mathematics), so every item below is for every lens: Code, Math and Both take the same Warm-up and the same Core.

**Warm-up** (`46-01-ex1`, about 5 minutes): show that the word `1010` passes the parity check.

**Core** (`46-01-ex2`, about 10 minutes): no linear map from pairs of rationals reaches every triple, in spaces written as products; one lemma you need is not in this lesson.

**Stretch** (`46-01-ex3`, off the clock): the four questions in a second area, derivatives over ℝ.

**Read the proof state** (`46-01-st`, off the clock): the dimension count of the parity check, step by step, and the instance its first step needs.

:::exercises

## EXPLAIN IT

Open `math/chapters/46-mathlib-in-depth/NOTES.md` (run `./prove notes 46` first if it does not exist yet) and answer the three prompts under 46-01, about your Core proof `no_surjection`:

1. What I proved, and why the statement says what I meant.
2. Which hypothesis or definition, if changed, breaks it.
3. What this proof does not establish.

Compare your answers with "46-01 check your explanation" in `math/chapters/46-mathlib-in-depth/HINTS.md`.

## CARDS

```card
id: 46-01-a
q: You need a lemma from a Mathlib area you have never opened. Which four questions do you ask, in which order, and when do you stop?
a: Where does it live (folder and file); which definition or structure carries the idea; which lemmas say what the definitions mean (API); which lemmas connect the area to what you have (bridges, and the main theorem as a tool). Stop as soon as your goal closes, which needs lemmas in hand: at the API or bridge layer, or by a search hit at any point.
```

```card
id: 46-01-b
q: Rank–nullity applied to the parity check, in a file that imports only linear algebra and `Mathlib.Data.ZMod.Basic`, gives: {{output 46-mathlib-in-depth/demos/MissingFieldInstance lean}} An assistant summarises: "Mathlib has no rank–nullity theorem for ZMod 2." Is the summary accurate?
a: No. The theorem covers every ring with a `HasRankNullity` instance, and fields have one. Lean does not know that `ZMod 2` is a field in this file: that instance lives in `Mathlib.Algebra.Field.ZMod`, which the file does not import. Add the import and the same line compiles.
```
