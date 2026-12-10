<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-32 `show` is refused in every math item

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner). Not blocking for 32-01, which uses `change` instead; it will bite learners on every math path, who were taught `show` in 04-04. Recorded 2026-12-02 by the 32-01 builder.

## Evidence

- `PROVE_MATH_JOBS=1 ./prove check 32-01-st --reference` with `show 3 < 5` and `show m < 7` in the protected `BelowFixed.lean` (imports `Mathlib.Data.Set.Image` only) printed:
  `policy: \`show 3 < 5\` is unknown to the course registry (it is not a tactic this course teaches), so it cannot be used here (line 18, BelowFixed.three_below_five)`.
- With `Mathlib.Data.Set.Image` imported, `Lean.Parser.runParserCategory env \`tactic "show 3 < 5"` returns the syntax kind `Mathlib.Linter.Style.show`, not the core `Lean.Parser.Tactic.show` that `generated/tactics.core.json` registers at 04-04. `change`, `have`, `intro`, `omega`, `ext`, `unfold`, `rw`, `rintro` and `exact` parse to their core kinds under the same import.

## What the chapter does now

32-01 (examples `SeniorAccounts.lean`, `MultiplesOfFour.lean`, the solution of `32-01-st`) restates goals with `change` (registered at 07-01 on every path). Other chapter 32 builders already use `change` too.

## Request

Register the kind `Mathlib.Linter.Style.show` as the `show` entry in the math registry (same lesson, 04-04, same meaning), or map it to the core entry in the worker. Then a learner who writes `show` in a math item is graded as in the spine.

## Also observed (engine, not chapter 32 specific)

A learner file whose only remaining `-- GAP` marker sits on a working answer line is graded as a starter and reports "starter state not as expected: expected sorry …, got pass" instead of "g2 still has its GAP marker" (AUTHORING §7.6). Reproduced on 32-01-ex1 and on 05-03-ex1 (scratch copy, marker appended to the last answer line).

## Input of `⊆`

`site/lib/lean-highlight.mjs` gives `\sub` as the input of `⊆`. The Lean 4 editor's abbreviation table was not available on the build machine to confirm it, so 32-01 prints `\subseteq` (the LaTeX name). The site owner may confirm which abbreviations the editor accepts and align the card and the lesson.

## Site owner, 2026-12-02 (branch round): resolution

Input of `⊆`: in the editor table `\sub`, `\ss` and `\subseteq` all give `⊆`; the site's card now shows `\subseteq`, as 32-01 does.

## Engine owner resolution (branch fixes, 2026-12-02)

Resolved: the worker records a tactic another package declares `@[tactic_alt k]` for a tactic of the toolchain under `k`, so Mathlib's `show` is the 04-04 `show` (selftest row 274). Chapters may use `show` again.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (row 274). No engine item open.
