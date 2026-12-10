---
id: 46-gate
tier: gate
minutes: 50
lesson: 46-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 46: bring a contribution to standard

## Requirement

The course's math package has a small library file, `NullityApi.lean`, about the **nullity** of a
linear map: the dimension of its kernel. It is a course library, not a real Mathlib pull request,
but it is reviewed the way lesson 46-02 describes. The draft called the definition `kerDim`; the
reviewers asked for `nullity`, the textbook's word, and the definition now has that name. Other
files of the package were written against the merged draft and still say `kerDim`. Before the file
is proposed upstream, the reviewers asked for four things.

1. **A docstring on the definition.** `nullity` ships as the draft wrote it, with none. Add one
   inside GAP `s1` that says what it computes. You may keep its body.
2. **The new name, without breaking anyone.** Files that say `kerDim` must still compile, so keep
   `kerDim` in GAP `s2` as a deprecated alias of `nullity`, in the definition form of exercise
   46-02-ex1, dated `2026-12-08`, the day of the reviewers' comment. Leave the `def kerDim …`
   header line as shipped.
3. **Four lemmas** the reviewers want in the interface, rank–nullity stated with `nullity` among
   them, each proved.
4. **`#lint` clean:** Mathlib's declaration linters find nothing in the whole file.

Part B asks three naming questions in `ANSWERS.toml`: for each statement below, write the name the
convention gives it inside `namespace NullityApi` (no prefix). Mathlib's
[naming guide](https://mathlib.org/contribute/naming.html) lists the word it uses for each symbol
(lesson 46-02, "Names say what the statement says"). None of these lemmas is in the file.

- `name_le`: `[FiniteDimensional K V] (f : V →ₗ[K] W) : nullity f ≤ finrank K V`.
- `name_comp`: `[FiniteDimensional K W] (f : V →ₗ[K] W) (g : W →ₗ[K] U) : nullity (g ∘ₗ f) ≤ nullity f + nullity g`,
  where `U` is a third vector space over `K` and `g ∘ₗ f` is "`g` after `f`".
- `name_pos_iff`: `[FiniteDimensional K V] (f : V →ₗ[K] W) : 0 < nullity f ↔ ¬ Function.Injective f`.

Each statement carries the finiteness it needs: `finrank` is 0 on an infinite-dimensional space
(lesson 46-01), and without the hypothesis all three are false. A bracketed instance argument such
as `[FiniteDimensional K V]` does not appear in a name; `_of_` is for hypotheses the caller passes
by hand.

Use Mathlib's rank–nullity theorem as a tool; nothing here asks you to re-prove it.

## Required interface

`NullityApi.lean`, namespace `NullityApi`, imports `Mathlib.LinearAlgebra.FiniteDimensional.Lemmas`
and `Mathlib.Tactic.Linter.Lint` only. The file supplies
`variable {K V W : Type*} [DivisionRing K] [AddCommGroup V] [Module K V] [AddCommGroup W] [Module K W]`
and `open Module`, so every statement below is about linear maps `f : V →ₗ[K] W` over a division
ring `K` (a field is one).

| Name | Statement or type | You |
|---|---|---|
| `nullity` | `(f : V →ₗ[K] W) : ℕ`, body `finrank K (LinearMap.ker f)` | add the docstring (`s1`) |
| `kerDim` | `(f : V →ₗ[K] W) : ℕ`, the draft's name for `nullity` | keep it as a documented, dated deprecated alias of `nullity` (`s2`) |
| `finrank_range_add_nullity` | `[FiniteDimensional K V] (f : V →ₗ[K] W) : finrank K (LinearMap.range f) + nullity f = finrank K V` | prove (`g1`) |
| `nullity_eq_zero_iff` | `[FiniteDimensional K V] (f : V →ₗ[K] W) : nullity f = 0 ↔ Function.Injective f` | prove (`g2`) |
| `nullity_pos_of_finrank_lt` | `[FiniteDimensional K V] [FiniteDimensional K W] (f : V →ₗ[K] W) (h : finrank K W < finrank K V) : 0 < nullity f` | prove (`g3`) |
| `nullity_zero` | `nullity (0 : V →ₗ[K] W) = finrank K V` | prove (`g4`) |

The bodies of `nullity` and `kerDim` are yours: they may use `nullity`, `Module.finrank` and
`LinearMap.ker` and the subspace plumbing they need, nothing else. The four theorems pin down what
`nullity` computes: each theorem fails for any wrong body of `nullity`, so a body that does not
compute the dimension of the kernel makes one of them false. No helper is needed; leave the
`helpers` region empty (this chapter's checker refuses a helper whose statement mentions a linear
map).

Tactic policy: what the course has introduced by lesson 46-02 on the Mastery (mathematics) path,
for example `rw`, `exact`, `have`, `omega`, `simp` and `linarith`. Mathlib's lemma names are yours
to find, so any name the imports provide is accepted; the search tactics (`exact?`, `apply?`,
`rw?`, `hint`) are refused in the graded file. Use them in a scratch file. `@[nolint …]` is refused
too: answer what a linter reports instead of silencing it.

## What the grader checks

`./prove check --gate 46` grades `NullityApi.lean` and `ANSWERS.toml`. A pass means:

- The four theorems are locked: each must exist with exactly the statement above.
- No `sorry` remains, and every proof stays within the standard axioms (`propext`,
  `Classical.choice`, `Quot.sound`).
- `nullity` uses only the names listed above, and the four theorems that pin it down are proved.
- Hidden checks: a downstream file that writes `kerDim` compiles, Lean prints its deprecation
  warning naming `nullity`, and `kerDim f` is still the dimension of the kernel; a witness applies
  `nullity_pos_of_finrank_lt` to the zero map from `ℚ³` to `ℚ²`, so its hypothesis can hold; and
  `#lint` runs Mathlib's default declaration linters on your whole file (docstrings on definitions,
  names of definitions, `since` dates, unused arguments and the others in the set). A clean `#lint`
  says the declaration linters found nothing. It does not say the code is correct, and it does not
  know who uses your names: that is what the downstream check is for.
- Style linters (line length, `show`, flexible tactics) are off in this file: a project switches
  them on with `set_option linter.mathlibStandardSet true` (lesson 46-02), and a gate refuses
  `set_option`. A few Mathlib linters are on by default and may still warn while the file
  compiles; warnings are not graded.
- Each answer in `ANSWERS.toml` is one of the names the convention allows; a wrong one is named
  with its lesson, never with the answer.
- The tactic policy of lesson 46-02, and in a gate `axiom`, `set_option`, `attribute`,
  `native_decide` and the other constructs of AUTHORING §7.9 are refused in your regions.

When the hidden `#lint` fails, the report is printed on one line, may be cut short with `…`, and
may leave out the blocks of later linters. To read it whole, add a line `#lint` at the end of
`NullityApi.lean` in your editor, read the report in the Infoview, and delete the line before you
check.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
replay by Lean's checker are hard to fake; the tactic policy is honour-system level for a learner who owns
the files. Local runs are not a sandbox: elaborating a Lean file runs code, and `./prove check
--sandbox` does not cover the math package yet (lesson 41-05).

The paper item is `PAPER.md`; its rubric is "46-gate paper rubric" in
`math/chapters/46-mathlib-in-depth/HINTS.md`. If the gate fails, read which check and which name
the report gives; most checks also name a lesson to revisit. Retake on the twin
(`./prove check --gate 46 --twin`) after at least a day.

File: `math/chapters/46-mathlib-in-depth/gate/NullityApi.lean`, with `gate/ANSWERS.toml`.

Done when: `./prove check --gate 46` prints "goal met: pass".
