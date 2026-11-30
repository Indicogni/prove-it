<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 Chapter 05 integration: what the integrator changed, and what still waits on the engine or the site

Status: open question (site generator owner; engine owner). Recorded 2026-11-29 by the chapter 05 integrator. Evidence for every item is in `AUDIT-LOG/05.md`, entry "05 chapter integration".

## 1. `{{name …}}` and `{{tactic …}}` are written as code spans in all six lessons

**Evidence.** `node site/build.mjs` failed with 29 errors, all "unknown constant/tactic in {{name …}}/{{tactic …}}" in 05-03 to 05-06 (same cause as `open-05-04-site-registry-keys.md`). The built pages showed the raw text `[name False.elim]` (class `subst-missing`) in place of the name. On a scratch copy of `site/` keyed by the registries' real fields (`e.id`, an alias `<;>` → `then-all`, `r.constant`), every substitution resolved, and the build then failed with 29 "link to missing fragment: /learn/prove-it/reference/#name-…" errors, because the reference page emits no `#name-…` or `#tactic-…` anchors. So the substitutions cannot build until both generator fixes land.

**What chapter 05 does now.** Every lesson writes these names as plain code spans, so the chapter builds with 0 errors and no page shows a missing substitution. Each name was checked against the registries: it exists, and its introducing lesson is at or before the lesson that names it (`Or.inl`/`Or.inr` 05-02; `False.elim`, `absurd`, `exfalso`, `contradiction` 05-03; `Iff.intro`, `Iff.mp`, `Iff.mpr`, `case`, `next`, `all_goals`, `<;>` (`then-all`) 05-04; `Classical.em`, `Classical.byContradiction`, `mt`, `by_cases` 05-06; `Nat.dvd_trans` 03-04; `intro` 04-03; `exact` 03-02).

**Restore when the site fix lands** (05-01 and 05-02: the tables in `open-05-01-registry-links.md` and `open-05-02-registry-name-lookup.md`). For 05-03 to 05-06, search the sentence and replace the code span:

| Lesson | Sentence starts | Code span → substitution |
|---|---|---|
| 05-03 | "In {{lesson 05-02}} you met `Or`" | `` `Or.inl` ``, `` `Or.inr` `` → `{{name Or.inl}}`, `{{name Or.inr}}` |
| 05-03 | "The library names the same step" | `` `False.elim` `` → `{{name False.elim}}` |
| 05-03 | "The library packages" | `` `absurd` `` → `{{name absurd}}` |
| 05-03 | "`exfalso` replaces any goal" | `` `exfalso` `` (first word), `` `False.elim` `` → `{{tactic exfalso}}`, `{{name False.elim}}` |
| 05-03 | "`contradiction` closes any goal" | first word → `{{tactic contradiction}}` |
| 05-03 | "In the zero case, `absurd` takes" | → `{{name absurd}}` |
| 05-03 | "Where does `False.elim` come from?" and "and `False.elim` is that recursor" | → `{{name False.elim}}` |
| 05-04 | the three bullets "`Iff.intro`: give both directions", "`Iff.mp`: …", "`Iff.mpr`: …" | → `{{name Iff.intro}}`, `{{name Iff.mp}}`, `{{name Iff.mpr}}` |
| 05-04 | the four bullets under "Goals with names" | re-add ` ({{tactic case}})`, ` ({{tactic next}})`, ` ({{tactic all_goals}})`, ` ({{tactic <;>}})` after the leading code span |
| 05-04 | "each bullet chains with `Nat.dvd_trans`" and "Its only library fact is `Nat.dvd_trans`" | → `{{name Nat.dvd_trans}}` |
| 05-05 | "and `False.elim` is its name" | → `{{name False.elim}}` |
| 05-05 | "After `intro`, the context holds" | `` `intro` ``, `` `exact` `` → `{{tactic intro}}`, `{{tactic exact}}` |
| 05-05 | "From there, `absurd` or `False.elim` finishes" | → `{{name absurd}}`, `{{name False.elim}}` |
| 05-06 | "The `#check` card of `Classical.em`" and "that is `Classical.em`, whose card" | → `{{name Classical.em}}` |
| 05-06 | "The tactic `by_cases` takes" | → `{{tactic by_cases}}` |
| 05-06 | "so `Classical.byContradiction` rests on" | → `{{name Classical.byContradiction}}` |
| 05-06 | "The name `mt` comes from" | → `{{name mt}}` |

**Request.** Site owner: key the registries by their real fields, alias `<;>` to `then-all`, and emit `#name-<Const>` and `#tactic-<id>` anchors on the reference page. Then apply this table and the two tables named above in one change and rebuild.

## 2. `generated/out/` and `./prove check` print error files differently

**Evidence.** For every passing example the generated output equals the terminal output line for line. For the nine error demos the lessons quote (`ArrowIsNotHence`, `ClassicalStuck`, `ContradictionFails`, `IffNotAnArrow`, `NoDecisionForProp`, `NotGoalMoves`, `WitnessFails`, `WrongSide`, and `Vacuous`, which passes and matches), `generated/out/<key>.txt` holds every Lean message in `file:line:col: error:` form, while `./prove check <file>` prints "elaborated: N errors, the first at line L:" and only the first message, indented. A learner who runs `./prove check chapters/05-connectives/demos/NotGoalMoves.lean` sees one of the three errors that 05-03 shows.

**What chapter 05 does now.** The lessons present these blocks as Lean's output (reveal texts, `:::read-the-error`), not as the terminal line of `./prove check`; the IN YOUR EDITOR beats quote `:::expected` only for passing examples, where the two agree.

**Request.** Engine owner: make `./prove dev facts` write the same rendering `./prove check` prints (or give `check` a flag that prints every message, and name it in the lessons).

## 3. Known `./prove dev gen --check` problems

`./prove dev gen --check` reports "the starter differs from the challenge rebuilt from its solution" for `review/NoDeleteWhenSuspended.lean` and `ai/1-needless-classical/NotEditorProof.lean`. Both ship a proof inside their GAP region on purpose (the teammate's flawed proof; the assistant's correct proof). Recorded in `open-05-engine-requests.md` §4 and `open-05-06-engine-and-site.md` §2; no chapter change can remove it without losing the item.

## 4. Generator rendering notes (site/lib, not chapter files)

- At 390 px the "Copy" button in the header of the `:::built-but` output block wraps to two lines ("COP" over "Y").
- The `:::tree` of `AndSwap` is wider than a phone; it scrolls inside its own focusable box (`tabindex=0`), which §10.7 allows.

## 5. A site test assumes chapter 05 is unreleased

`node --test site/test/*.test.mjs`: 21 pass, 1 fails. The failing test ("build: the course repository builds, old URLs redirect to the course map until chapters ship", `site/test/site.test.mjs`) asserts `/learn/prove-it/chapters/05 /learn/prove-it/#ch-05 301`. Now that chapter 05 builds, `dist/_redirects` has `/learn/prove-it/chapters/05 /learn/prove-it/05-connectives/ 301`, which is what AUTHORING §10.1 asks for once a chapter is released. **Request:** site owner, point the assertion at an unreleased chapter or at `05-connectives/`.
