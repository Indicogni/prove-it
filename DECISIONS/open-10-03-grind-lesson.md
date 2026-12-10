<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-10-03 What lesson 10-03 (`grind`) needs from the site, the engine and the integrator

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open. Recorded 2026-12-01 by the 10-03 lesson builder. Blocking only for 10-03's "lint: 0 errors" (§16.2, item 1); everything else has a working form today and a restore step below. The lesson does not edit `tools/`, `site/`, `chapter.json` or `figures.json`.

## 1. The construct `@[grind]` cannot be written in lesson front matter (site and engine readers)

**Evidence.** `chapter.json` lists `constructs: [@[grind]]` for 10-03. With that list in the front matter, `node site/build.mjs` reports:

```text
error    chapters/10-automation/lessons/03-grind.md:12  flow list for "constructs" may hold only scalars
error    chapters/10-automation/lessons/03-grind.md:1  missing front-matter key "constructs"
```

and `./prove dev gen --check` reports "front matter does not parse" (the engine's `scalar` in `tools/Common/FrontMatter.lean` refuses an unquoted item that starts with `@`). The quoted form `"@[grind]"` passes the engine but not the site, which refuses brackets even inside quotes. Same cause as `open-01-04-front-matter-constructs.md` and `open-02-01-front-matter-constructs.md`; 10-01's `@[simp]` has it too.

**What the lesson does now.** `constructs: []`, so both readers parse the file and `dev gen` reads its commits. One error remains in each reader: "constructs [] differs from the schedule in chapter.json [@[grind]]". REASON teaches `@[grind]` ("Telling `grind` what it may use", with the `demos/GrindAnnotated.lean` fence).

**Restore when resolved:** `constructs: ["@[grind]"]` (or the respelled token).

**Request.** As in open-02-01: accept double-quoted flow-list items holding brackets in the site's `parseFrontMatter`, comparing the unquoted text with `chapter.json`.

## 2. A title that starts with a backtick must be quoted (note, no change needed)

The engine's reader refuses an unquoted value that starts with `` ` ``, so `title: `grind`` made `dev gen` report "front matter does not parse". The lesson writes `title: "`grind`"`; the site strips the quotes, so the page title matches `chapter.json`. 10-04 has the same title shape.

## 3. `induction k with | zero | succ` is refused in a GAP (global rows, open-10-integrator-requests §2)

**Evidence.** The first reference for `10-03-ex2m`'s `steps_closed_form` used `induction k with | zero => simp | succ k ih => grind`. `./prove check 10-03-ex2m --reference`: "policy: `Nat.zero` is not introduced in the course yet" and the same for `Nat.succ`.

**What the item does now.** The reference is `induction k`, then `· simp` and `· grind` (the step's hypothesis is inaccessible, and `grind` reads it anyway). HINTS level 3 says so. `induction k <;> grind` also passes.

**Restore when the rows land:** optional. The bullet form stays correct; HINTS may then show the `with` form as well.

## 4. Helper lemmas that write `*` or `<` are refused (global rows)

**Evidence.** On a scratch copy, `10-03-ex2` with two `@[grind]` helpers in its `helpers` region (`nextBackoffMs prevMs minMs maxMs = clampBackoffMs (prevMs * 2 + 10) minMs maxMs`, and the clamp's `if rawMs < minMs …` equation) and a bare `grind`: "policy: `prevMs * 2` is not part of the course yet … (construct `«term_*_»`)" and the same for `«term_<_»`. `grind` itself closed the goal.

**What the item does now.** The `helpers` region stays (optional, empty in the reference). HINTS teach the two routes that pass: naming both definitions, or naming `nextBackoffMs` and the worked lemma `clampBackoffMs_in_bounds`. The lesson's third way ("tag a lemma, or name it in the call") is exercised by the second route.

**Request.** The `«term_*_»`, `«term_<_»` and `«term_+_»` rows of open-10-integrator-requests §2.

## 5. `--reference` on an `ANSWERS.toml` item reports starter state (engine)

**Evidence.** `./prove check 10-03-st --reference` prints "starter state: no answer yet; write one for which_input, missing_fact, blackbox_or_real". The protected file lists accepted answers as arrays (`answer = ["B", "b"]`), and `gradeAnswers` reads the learner side with `strOf?`, so the reference reads as empty. The learner walk on a scratch copy grades correctly: right answers give "goal met: every answer matches the protected answers (3 questions)", and wrong answers name each question and lesson 10-03. The planted selftest item `05-06-ex3` behaves the same way under `--reference` (it reports the `lesson` field instead).

**Request.** Under `--reference`, grade an answers item by checking that every protected table has a non-empty accepted list (or by feeding its first accepted answer), so `check --all` can report "goal met" for it.

## 6. The `grind-failed` message kind (already filed)

Read-the-error uses `10-automation/demos/OmegaCongruence` today, and the `grind` reports are quoted as `⊢`-free fragments of the pinned docstrings of `GrindBlackBox`, `GrindMissingHyp` and the new `GrindInstances`. Restore per `open-10-engine-requests.md` §3.

## 7. Added by this lesson (for the integrator's record)

- `chapters/10-automation/demos/GrindInstances.lean`: pins the e-matching instances `grind` writes for "three steps of two" (`set_option trace.grind.ematch.instance true in`, under `#guard_msgs`). No sidecar; it passes.
- `chapters/10-automation/examples/ClampBackoff.lean` (lab model, anchors `c1`–`c4`, `g1`).
- Figure I66 as three stepped frames, `figures/I66-1-…`, `I66-2-…`, `I66-3-…`. I66 was already registered; no new figure ID is needed.
- No new misconception tag; the lesson uses `omega-sees-functions`, `failure-means-false`, `grind-sees-definitions` and M45.

## 8. Fixer round 1 (2026-12-01): §1 applied with the bracket-free id

**Chapter applied.** `chapter.json` and the 10-03 front matter now both list `attr-grind`, the registry's id for `@[grind]` (`generated/constructs.core.json`); 10-01 does the same with `attr-simp` (`open-10-01-simp-lesson.md` §6). With that spelling `node site/build.mjs` and `./prove dev gen --check` report no chapter 10 error. `node scripts/ci/split-check.mjs` now reports "10-03: constructs disagree with generated/schedule.constructs.json", because the schedule row still says `"items": ["@[grind]"]`. That row belongs to the integrator: `open-10-integrator-requests.md` §8 asks to respell it `attr-grind`.

New figure: I66b (the e-matching cascade, three frames), registered in `figures/figures.json` and `chapter.json`; I66's form is now `F` (stepped frames).

## Integrator resolution (2026-12-01)

- **§1: resolved.** The registry key `@[grind]` is respelled `attr-grind` in the registry and the schedule.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 engine half done (quoted `"@[grind]"` parses), §5 done (answers under `--reference`), §6 done (kind `grind-failed` exists). No engine item open.
