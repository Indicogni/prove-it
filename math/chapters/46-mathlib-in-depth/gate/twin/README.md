---
id: 46-gate-twin
tier: twin
minutes: 50
lesson: 46-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 46 twin: the same standard, another contribution

## Requirement

The course's math package has a small library file, `TriangleApi.lean`, about the **triangular
numbers** `0 + 1 + ⋯ + n` of lesson 34-02. It is a course library, not a real Mathlib pull
request, reviewed the way lesson 46-02 describes. The draft called the definition `gaussSum`; the
reviewers asked for `triangle`, and the definition now has that name. Other files of the package
still say `gaussSum`. Before the file is proposed upstream, the reviewers asked for four things.

1. **A docstring on the definition.** `triangle` ships as the draft wrote it, with none. Add one
   inside GAP `s1`. You may keep its body.
2. **The new name, without breaking anyone.** Keep `gaussSum` in GAP `s2` as a documented,
   deprecated alias of `triangle`, dated `2026-12-08`. Leave the `def gaussSum …` header line as
   shipped.
3. **Four lemmas** the reviewers want, each proved. The last one counts pairs, and Mathlib's count
   of the subsets of a given size is its tool: an area's main theorem, used as in lesson 46-01.
4. **`#lint` clean.** `@[nolint …]` is refused.

Part B asks three naming questions in `ANSWERS.toml`: for each statement, write the name the
convention gives it inside `namespace TriangleApi` (no prefix). Mathlib's
[naming guide](https://mathlib.org/contribute/naming.html) lists the word it uses for each symbol
(lesson 46-02, "Names say what the statement says").

- `name_add`: `triangle (m + n) = triangle m + triangle n + m * n`.
- `name_le`: `triangle n ≤ n * n`.
- `name_eq_zero`: `triangle n = 0 ↔ n = 0`.

## Required interface

`TriangleApi.lean`, namespace `TriangleApi`, imports `Mathlib.Algebra.BigOperators.Group.Finset.Basic`,
`Mathlib.Data.Nat.Choose.Basic`, `Mathlib.Data.Finset.Powerset`, `Mathlib.Tactic.Ring` and
`Mathlib.Tactic.Linter.Lint` only.

| Name | Statement or type | You |
|---|---|---|
| `triangle` | `(n : ℕ) : ℕ`, body `∑ i ∈ Finset.range (n + 1), i` | add the docstring (`s1`) |
| `gaussSum` | `(n : ℕ) : ℕ`, the draft's name for `triangle` | keep it as a documented, dated deprecated alias of `triangle` (`s2`) |
| `triangle_succ` | `(n : ℕ) : triangle (n + 1) = triangle n + (n + 1)` | prove (`g1`) |
| `two_mul_triangle` | `(n : ℕ) : 2 * triangle n = n * (n + 1)` | prove (`g2`) |
| `triangle_eq_choose` | `(n : ℕ) : triangle n = (n + 1).choose 2` | prove (`g3`) |
| `card_powersetCard_two_range` | `(n : ℕ) : ((Finset.range (n + 1)).powersetCard 2).card = triangle n` | prove (`g4`) |

`∑ i ∈ Finset.range (n + 1), i` is read "the sum over `i` in `{0, …, n}` of `i`" (lesson 34-02);
`(n + 1).choose 2` is "`n + 1` choose 2", the number of ways to pick two of `n + 1` objects (lesson
34-05); `s.powersetCard 2` is the finite set of two-element subsets of `s`, and `.card` its number
of elements. The bodies of `triangle` and `gaussSum` are yours: they may use `triangle`,
`Finset.sum`, `Finset.range` and arithmetic. The four theorems pin down what `triangle` computes:
each fails for any wrong body of `triangle`. Leave the `helpers` region empty. The
theorems have no hypotheses, so there is no witness; hidden checks apply them at `n = 4`.

Tactic policy: as for the gate, what lesson 46-02 has introduced on the Mastery (mathematics) path,
with any Mathlib name the imports provide and no search tactics in the graded file.

## What the grader checks

`./prove check --gate 46 --twin` grades `TriangleApi.lean` and `ANSWERS.toml` with the gate's
checks: the locked statements, no `sorry`, standard axioms, the names the body of `triangle` may
use and the four theorems that pin it down, a hidden downstream file that writes `gaussSum` and must compile with Lean's deprecation warning
naming `triangle` (and `gaussSum 4` must still be 10), Mathlib's default declaration linters (`#lint`) on
your whole file, the three names of part B, and the tactic policy of 46-02. A clean `#lint` says
the declaration linters found nothing; it does not say the code is correct. Warnings are not
graded. When the hidden `#lint` fails, the one-line report may be cut short with `…` and leave out
later linters' blocks; to read it whole, add a line `#lint` at the end of `TriangleApi.lean` in your
editor, read the Infoview, and delete the line before you check. How much to trust a local pass is
as for the gate (`gate/README.md`).

The paper item is `PAPER.md`; its rubric is "46-gate-twin paper rubric" in
`math/chapters/46-mathlib-in-depth/HINTS.md`.

File: `math/chapters/46-mathlib-in-depth/gate/twin/TriangleApi.lean`, with `gate/twin/ANSWERS.toml`.

Done when: `./prove check --gate 46 --twin` prints "goal met: pass".
