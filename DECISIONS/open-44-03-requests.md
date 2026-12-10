<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-44-03 Requests from lesson 44-03 (a first tactic)

Status: open. §1 is **blocking** for the graded items of 44-03 (and of every chapter-44 item whose solution names a new goal or throws an error); §2 is a correction to the row list of `DECISIONS/open-44-requests.md` §1; §3 records a figure the lesson added. Recorded 2026-12-08 by the 44-03 lesson builder.

## 1. Engine owner: registry entries for the name literal `` `n `` and for `throwError` (blocking)

**Evidence.** Scratch copy `.prove-out/scratch/44-03/course` (rsync of the repository; deleted after the run) with schedule rows added for `syntax`, `` `(tactic| …) ``, `` `(…) ``, `macro`, `macro_rules` (43-01), `(← e)`, ``` ``n ```, `m!` (44-01), `elab` (44-02) and `elab_rules` (44-03), and `search = true` set on each item. `./prove --root <copy> check <ID> --reference` then failed only on:

- `` policy: ``mp` is not part of the course yet, so it cannot be used here (construct `quotedName`) `` and the same for `` `mpr `` as construct `name` (44-03-ex1, line 19 and 20: `mkFreshExprMVar … (userName := `mp)`), and for `` `h ``, `` `left ``, `` `right `` (44-03-ex3: `goal.intro `h`, the `split_and` step);
- `` policy: `throwError m!"…"` is not part of the course yet, so it cannot be used here (construct `termThrowError__`) `` in every item (44-03-ex1, ex2, ex2m, ex3).

Adding entries for both kinds to the copy's `tools/registry/constructs.core.json` had no effect (`./prove --root <copy> dev constructs` reported "not registered yet (2 tokens): `n throwError"), so the registry is the engine's to change. The chapter's code style requires both: "New goals get names: `mkFreshExprMVar t (userName := `left)`" and "`throwError m!"…{indentExpr e}"`".

**Request.** Registry entries for the term kind `Lean.Parser.Term.quotedName` (its name atom is reported as kind `name` in a named argument) with the reading "the name n", and for the term macro `termThrowError__` (`throwError`), with demos; rows at 44-01 (`throwError` with `Lean.throwError`, or at 44-02 where `throwError` is first written; `` `n `` at 44-03, where the first new goal gets a name).

**What the chapter does now.** The items keep both, as the style requires; their references fail check 12 on the real repository until §1 here and §1 of `open-44-requests.md` land (AUDIT-LOG/44.md, 44-03 entry). With them, every 44-03 reference passes on the copy (`search = true` set temporarily for ex1, ex2, ex2m; never shipped).

## 2. Integrator: the row `Lean.getLCtx` should be `Lean.MonadLCtx.getLCtx`

**Evidence.** `chapters/44-writing-tactics/demos/TacticApi.lean` pins `#check getLCtx` as `Lean.MonadLCtx.getLCtx {m : Type → Type} [self : MonadLCtx m] : m LocalContext`; `Lean.getLCtx` is an export of that constant. Check 12 on the copy names the constant it resolved: `` `Lean.MonadLCtx.getLCtx` is a real library name, but it is not introduced in the course yet ``.

**Request.** In the 44-03 row (and in `chapter.json` 44-03 `constructs` and the lesson's front matter, which equal it), write `Lean.MonadLCtx.getLCtx` instead of `Lean.getLCtx`, or have the registry treat an export as its target. The lesson keeps `Lean.getLCtx` in its front matter until the integrator decides, so that it equals `chapter.json`.

## 3. Figure I4403 added (applied)

`figures/I4403-which-context-a-tactic-sees.svg` (S, 44-03, misread "a tactic sees the hypotheses the Infoview shows") is registered in `figures/figures.json` and placed in `chapter.json` (44-03 `figures`, `figures_home`). Both lists are now sorted by number, because `split-check` compares their order.

## Integrator resolution (Mastery fixes, 2026-12-09)

§1 landed: registry entries `throwError` (`Lean.termThrowError__`, 44-02) and `` `n `` (`Lean.Parser.Term.quotedName`, 44-03; the `name` atom is judged with it). §2 applied: the 44-03 row and 44-03's lists write `Lean.MonadLCtx.getLCtx`.
