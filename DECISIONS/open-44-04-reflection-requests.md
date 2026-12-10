<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-44-04 Requests from lesson 44-04 (proof by reflection)

Status: open. §1 and §2 add to `DECISIONS/open-44-requests.md` §1 (blocking for the graded Core items `44-04-ex2` and `44-04-ex2m`, as every meta item of chapter 44 is until §1 there lands). §3 records a figure registration. Recorded 2026-12-08 by the 44-04 lesson builder.

## 1. Engine owner and integrator: `throwError` is a syntax kind with no registry entry (blocking)

**Evidence.** `./prove check 44-04-ex2 --reference` (and `44-04-ex2m`) on the real repository lists, besides the constants of open-44-requests §1, `policy: \`throwError m!"decide_prop: some assignme…\` is not part of the course yet, so it cannot be used here (construct \`termThrowError__\`)`. On a scratch copy with `search = true` and rows for `elab`, ``` ``n ```, `(← e)` and `m!`, this was the only refusal left; replacing `throwError m!"…"` by the function application `Lean.throwError m!"…"` made both references pass every check, hidden suites included. `tools/registry/constructs.core.json` has no entry whose kind is `Lean.termThrowError__`: `./prove dev constructs` on the copy, with a schedule item `throwError`, reports "not registered yet (1 tokens): throwError". The row of open-44-requests §1 at 44-02 lists the constant `Lean.throwError`, which the macro form does not resolve to.

**Request.** A registry entry `throwError` (kind `Lean.termThrowError__`, a demo region in `tools/registry/core/Constructs.lean`) with a row at 44-02 beside `Lean.throwError`. Every chapter 44 item follows the course style `throwError m!"…{indentExpr e}"`, so 44-02, 44-03 and 44-05 items need it too.

**What the chapter does now.** The references keep `throwError m!"…"` (the course style); the refusal is recorded in `AUDIT-LOG/44.md`.

## 2. Integrator: two constant names in the 44-04 row

**Evidence.** The same runs report `Lean.ToExpr.toExpr` (what `toExpr f` resolves to) and `Eq` (the name quotation ``` ``Eq ``` in `isAppOfArity ``Eq 3`, used by `44-04-ex2m`). `chapter.json` lists `Lean.toExpr` for 44-04, which is not the constant Lean resolves; `Eq` has no row (only the notation `=` does).

**Request.** In the 44-04 row (and the lesson's front matter, which must equal `chapter.json`), replace `Lean.toExpr` by `Lean.ToExpr.toExpr`, and add `Eq` (or add `Eq` at 44-01 beside `Lean.Expr.isAppOfArity`, whose demo uses ``` ``Eq ```). The 44-04 lesson builder did not edit the construct lists: they are the lead's and the integrator's.

## 3. Figure I4404 registered (applied)

`chapters/44-writing-tactics/figures/I4404-who-does-the-work.svg`, row in `figures/figures.json` (form S, placement 44-04, misread "a short proof term means little was checked") and placement in `chapter.json` (`figures_home` and lesson 44-04 `figures`), in one change, as open-44-requests §8 allows.

## Integrator resolution (Mastery fixes, 2026-12-09)

§1 landed (`throwError` at 44-02). §2 applied: the 44-04 row writes `Lean.ToExpr.toExpr`; `Eq` is at 44-01.
