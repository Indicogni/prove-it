<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-07-02 The construct cap counts name parts, and two `ANSWERS.toml` quirks under `--reference`

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: §2 workaround dropped 2026-12-01 by the chapter 07 fixer (note under the engine resolution, below); engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question. §1 (site owner) is **blocking** for 07-02's "lint: 0 errors" (§16.2). §2 (engine owner) is not blocking; the item ships the workaround. Recorded 2026-12-01 by the 07-02 lesson builder.

## 1. The six-construct cap counts `congrArg` and the naming-convention parts

**Evidence.** `node site/build.mjs`:

```text
error    chapters/07-equality/lessons/02-rw-is-find-and-replace-with.md:1  at most six new constructs per lesson, library constants aside (found 8, §3.7)
```

The front matter copies `chapters/07-equality/chapter.json` exactly. `isLibraryConstant` in `site/lib/lint.mjs` treats only capitalised dotted names as constants, so it counts `▸`, `congrArg`, `#check`, `_comm`, `_assoc`, `_left`, `_right` and `succ`. The construct registry (`generated/constructs.core.json`) marks `congrArg` and the five name parts `counts: false`; by the registry the lesson counts two (`▸`, `#check`). Same cause as cause 2 of `DECISIONS/open-01-02-construct-count.md`.

**What the lesson does now.** Front matter equals `chapter.json`; the error stays in the build. Every listed item is taught (REASON, "Reading a lemma's name" and "Equality as a value", with `#check` cards from `demos/PrintEquality.lean`).

**Request.** Count by the registry's `counts` field instead of the dot test (as open-01-02 proposes).

**Restore when resolved:** rerun `node site/build.mjs` and record the verdict in `AUDIT-LOG/07.md`.

## 2. A protected `ANSWERS.toml` graded with `--reference`

**Evidence.** `07-02-st` has `ANSWERS.toml` (one question, `failing_rule`). With the protected copy written as the engine docs describe (`answer` a list of accepted strings, optional `lesson`), `./prove check 07-02-st --reference` prints for the answers file "starter state: no answer yet" (the list is read as an empty learner answer), and with `lesson = "07-02"` it prints "syntax-lints: `failing_rule.lesson` is not a field of an answer; keep `answer` only". The reference run grades the protected file as if it were a learner's.

**What the item does now.** The protected file has `answer = "Nat.mul_one"` (a string) and no `lesson`; `--reference` reports "goal met: every answer matches the protected answers (1 question)", and a wrong answer (`Nat.one_mul`) on a scratch copy is refused with "is not the answer; look at the proof state again".

**Request.** With `--reference`, compare the protected file with itself as the accepted set (first accepted string as the answer) and allow `lesson` there, so items can accept spelling variants (`mul_one`) and name a remediation lesson.

**Chapter applied (round-1 fixer, 2026-12-01), §1.** 07-02 no longer lists `▸` (moved to 07-03), `_left`, `_right` or `succ` (their naming row and cards moved to `CONCEPTS.md`, "More from the lesson"), so by the dot test the lesson now counts four constructs (`congrArg`, `#check`, `_comm`, `_assoc`), and `node site/build.mjs` reports no construct-cap error for 07-02. The request to count by the registry's `counts` field still stands for other chapters. The registry rows still place `▸`, `_left`, `_right`, `succ` and `Nat.succ_eq_add_one` at 07-02; `DECISIONS/open-07-integrator-requests.md` §3 asks to move or drop them.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§2:** **Resolved** with the canonical open-12-06-requests §1: under `--reference` (and `check --all`) the learner's `ANSWERS.toml`/`VERDICTS.toml` is written from the protected file (each first answer; each verdict with an evidence command of its first accepted subcommand on its target) and graded against it, so lists and `lesson` keys are no longer read as the learner's (selftest rows 220, 221).

**Chapter 07 fixer, 2026-12-01: §2 resolved.** The protected `ANSWERS.toml` of 07-02-st now gives `answer = ["Nat.mul_one", "mul_one"]` and `lesson = "07-02"`; `./prove check 07-02-st --reference` meets the goal.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §2 done (answers under `--reference`, selftest rows 220 onward). No engine item open.
