<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-01 Integrator requests from the chapter 01 lead

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); §2 and §9 resolved 2026-12-01 by the owner (DECISIONS/0006 #4, #5); otherwise open question (integrator). Recorded 2026-11-30 by the chapter 01 lead. Evidence: a policy spike on a scratch copy of the course (`./prove --root <scratch> check <ID> --reference`), the chapter's demos (`./prove check chapters/01-values-types-functions`: 28 passed, 3 as expected, 0 not met) and `node scripts/ci/split-check.mjs` ("all data files agree"). Two related requests have their own files: `open-01-construct-rows.md` (blocking for two items) and `open-01-stepper-model-format.md`. Site requests resolved 2026-12-01 by the site owner (#9, Integrator pass; a note under each).

## 1. Misconception placements for 01-00 (the math fast lane)

**Evidence.** `site/paths.json` puts 01-00 on `math-express` in place of 01-01 to 01-05, and `chapters/01-values-types-functions/chapter.json` gives 01-00 no misconceptions. On `math-express`, the first lesson that lists M51 or M67 is then 12-03, and the first that lists M86, M10 or M11 is none at all, so the coverage rule of AUTHORING §4.9 ("the first such lesson has a COMMIT distractor and a callout") would push the confrontation of truncated subtraction and floor division to chapter 12 for exactly the readers who need it early.

**What the chapter does now.** 01-00's two commits use `misc=M51`, `misc=M67` and `misc=M86` and the lesson places `:::misconception M51`, `M67` and `M86` callouts after the reveals (the site lint accepts a callout tested by a commit in the same lesson). Its trunk mentions M9, M10 and M11 without callouts.

**Request.** Add 01-00 placements to `site/misconceptions/M51.json`, `M67.json`, `M86.json` (and, if the integrator agrees they belong in a 45-minute lane, `M9.json` with note "preview", `M10.json` and `M11.json`), and the same entries to 01-00's `misconceptions` in `chapter.json`, in one change so that split-check stays green. The chapter lead did not edit either side, to keep split-check green meanwhile.

## 2. Reading a definition before 01-03 (ruling)

**Evidence.** The construct schedule introduces `def` at 01-03, but the register row of figure I5 (placed in 01-01) is "Evaluation as rewriting (`double (1 + 2)` to `6`)", and `CURRICULUM.md` asks 01-01 to show it in the Evaluation Stepper. `double` must be defined somewhere the learner can read it. Chapter 00 already showed one-line definitions (`clamp`, `isPrime`) with a gloss.

**What the chapter does now.** 01-01 and 01-02 show supplied one-line definitions (`double` in `demos/RewriteOrder.lean`; the supplied functions of `01-01-ex2`) with a one-sentence reading ("`double n` is `n + n`; lesson 01-03 shows how to write a definition like this one"). Learners write no `def` header before 01-03: every 01-01 and 01-02 GAP is a value inside a supplied definition, as in chapter 00. 01-02's code example, the quota check, is written as plain `#eval` expressions (`demos/QuotaCheck.lean`), so it needs no definition.

**Request.** Rule that reading a supplied one-line definition with a gloss is allowed before 01-03, or add `def` (reading only) to the 01-01 schedule cell.

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #4).** `def` gets a reading-only introduction at 01-01 (the second option), under the reading-only rule of AUTHORING §3.7 rule 5 (ruling 7). 01-01 and 01-02 keep their supplied one-line definitions with a reading; learners write `def` from 01-03 (01-00 on the fast lane). The integrator adds `def` to the 01-01 row marked reading-only once the engine reads the mark, with or after the site's registry-based count.

## 3. Two notations the demos use before their lessons

`#guard_msgs` has no registry row; every chapter since 00 shows it in fences, glossed as "the comment above is what Lean printed, and `#guard_msgs` fails the build if that changes". The binder name `_` ("an argument the function never uses") appears in two 01-04 demos (`always`, `firstOf`) before `_` is scheduled (02-03); 01-04 glosses it in one sentence, and no 01-04 exercise asks the learner to write it. **Request:** confirm both, or say which to rewrite.

## 4. Figure identifiers

The chapter registers five new concept figures, I191 to I195, in `figures/figures.json` and `chapter.json` (split-check agrees). The block I191 to I199 is taken by chapter 01 so that parallel chapter leads do not pick the same numbers; chapter 01 has not used I196 to I199. The new rows: I191 (an expression is a tree, 01-01), I192 (every value has one type, 01-02), I193 (division rounds down, 01-02), I194 (`f x y` versus `f (x, y)`, 01-03), I195 (what `#guard`, `rfl` and `decide` check, 01-05 and 01-00). I19 and I133 gained a 01-00 placement.

## 5. Promises other chapters make about chapter 01

- Chapter 02's README assumes "tests written with `#guard` and `example … := rfl`": 01-05 teaches both the term `rfl` and `by rfl`, and the term needs the `rfl` row of `open-01-construct-rows.md`.
- Chapter 00 says typing symbols comes in 01-01 (figure I41, "input"), `#check` in 01-02, and `./prove my-proofs init` from 01-05: 01-01, 01-02 and 01-05 keep these.
- Chapter 05 cites `decide` as lesson 01-05 for closed statements: 01-05 introduces it as a black box with a named territory (closed computations, no variables), as `CURRICULUM.md` asks.

## 6. The review grades under 01-06

`./prove check 01-review --reference` reports "tactics within the 01-06 policy" (the chapter's last lesson, `open-00-requests.md` §23). 01-06 is not on Essentials. The review's fix needs only `def`, `Int` and binary `-` (01-02, 01-03), so every path that reaches it can pass.

## Integrator pass, 2026-12-01

- **§1 applied.** `site/misconceptions/M51.json`, `M67.json` and `M86.json` now list a placement in 01-00 (first in each list), and 01-00's `misconceptions` in `chapter.json` lists M51, M67 and M86, in one change. `node scripts/ci/split-check.mjs`: "all data files agree". M9, M10 and M11 are not placed in 01-00: the lesson mentions them without a commit or a callout, and a placement promises both (§4.9). The lesson text is unchanged; its callouts already follow the reveals that test them.
- **§2 not ruled here.** Reading a supplied one-line definition with a gloss before 01-03 stays as built. Whether `def` (reading only) gets a 01-01 slot is a schedule change with a registry row; it belongs with `open-01-construct-rows.md` (engine owner and owner), not with the integrator.
- **§3 accepted as built.** `#guard_msgs` and the `_` binder appear only in demos and fences, each glossed in one sentence, and no exercise asks the learner to write either. No rewrite.
- **§4, §5, §6 checked.** I191 to I195 are registered in `figures/figures.json` and placed in `chapter.json`; the site build reports no figure warning for chapter 01. 01-05 teaches `#guard`, term `rfl`, `by rfl` and `by decide`; `./prove check 01-review --reference` passes "tactics within the 01-06 policy".
- **New, site.** The 01-01 title, "Expressions and `#eval`", renders its backticks literally in the page `<title>`, the `h1` and every `{{lesson 01-01}}` link. Same cause and request as `open-02-06-do-requests.md` §5 (02-05 and 02-06 have the same title shape); the title stays as `CURRICULUM.md` writes it until the site renders code spans in titles.

**Site owner, 2026-12-01: resolved.** The "New (site)" item, backticks in titles: resolved as `open-09-title-backticks.md`.

## Fixer round 1 (2026-12-01, chapter 01 fixer)

### 7. A constructs row for 01-00 (math-express)

**Evidence.** `generated/schedule.constructs.json` has no row for 01-00, and 01-00's `constructs` in `chapter.json` is empty, although on `math-express` (`site/paths.json`) 01-00 replaces 01-01 to 01-05. On that path the registry therefore introduces `#eval`, `#check`, `def`, `fun`, `→`, `{α}`, `#guard`, `example`, `theorem` and `by` only after 01-00, while 01-00's examples and items use them.

**Request.** One row for 01-00, package core, whose items are the union of the 01-01 to 01-05 rows (`#eval`, `\and`, `\to`, `namespace … end`, `Nat`, `Int`, `Bool`, `String`, `#check`, `(e : T)`, `/`, `-`, `def`, `fun x => …`, `→`, `f x y`, `f(x, y)`, `if … then … else`, `(· + 1)`, `{α}`, `@f`, `(α := Nat)`, `set_option`, `autoImplicit`, `#guard`, `example`, `theorem`, `by`, `:`), plus the 01-00 entries of `open-01-construct-rows.md`; the same list in `chapter.json`; and a lint exemption from the cap of six for a fast-lane lesson (`lane: math-fast`), which by design covers five lessons. The chapter will copy the row into the lesson's front matter once it exists (two of its items, `f(x, y)` and `{α}`, cannot be written in front matter today: `open-01-03-front-matter-constructs.md`, `open-01-04-front-matter-constructs.md`).

### 8. Library constants to register

**Evidence.** 01-06 mentions `Nat.add`, `Nat.succ`, `Nat.gcd` and `Nat.gcd_comm` in prose and `#check` fences (`demos/ProtectedNames.lean`, `demos/TheoremNames.lean`, `examples/FastLane.lean`), and writes `{{name Nat.add_comm}}` in its trunk; `node site/build.mjs` warns "{{name Nat.add_comm}} is first introduced in 07-02, after 01-06 (§3.7)". None of the four others has a registry row, so they stay code spans.

**Request.** Register `Nat.add`, `Nat.succ`, `Nat.gcd` and `Nat.gcd_comm` (core, introduced at 01-06 as names to read; each has its `#check` card in 01-06), and give `Nat.add_comm` an 01-06 mention row (it is read, not used, there), so that 01-06 can write `{{name …}}` for all five.

### 9. 01-00's third placement question, and its callouts

**Evidence.** The round-1 review asked for a third commit in 01-00 (implicit arguments) and for M10, M11 and M2 callouts. `node site/build.mjs` refuses a third commit: "COMMIT needs one or two commit blocks (found 3)" (§3.1), and a callout needs a commit that tests it.

**What the chapter does now.** The third placement question (what `#check (twice)` prints) sits in a "Write something before opening" fold in 01-00's LAB, and the placement rule is stated once, in RECALL: "if you miss two or more of the three, take lessons 01-01 to 01-05". No M10, M11 or M2 callout is added; the trunk teaches each idea.

**Request.** Either allow a third commit in lane lessons (`lane: math-fast`), whose COMMIT is a placement check (§2.7), and then place M10 in 01-00 (`site/misconceptions/M10.json`, `chapter.json`) so the chapter can turn the fold into commit c with its callout; or rule that the fold is the placement question.

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #5).** Accepted: a `lane: math-fast` lesson may have three `commit` blocks (AUTHORING §3.1, amended), because its COMMIT is the placement check of §2.7. The integrator places M10 in 01-00; the site lint accepts three blocks for that lane; then the chapter turns the fold into commit c with its M10 callout.

**Site owner, 2026-12-01: resolved.** The COMMIT lint accepts three `commit` blocks in a `lane: math-fast` lesson (DECISIONS/0006 #5).

## Integrator resolution (2026-12-01)

- **§7: resolved.** 01-00's row (schedule and `chapter.json`) is the union of the 01-01 to 01-05 rows, operator items included; the front matter lists the same items. `./prove dev constructs` already repeats a replaced lesson's introduction at 01-00 (`introsOf`), so the row changes no verdict.
- **§8: resolved with reading-only rows.** These are names to read in 01-06, not to write, which is what the reading-only introduction of DECISIONS/0006 #4 and #7 is for (the engine reads the mark, `reading_only` on a schedule row, this round). 01-06's row lists `Nat.add`, `Nat.succ`, `Nat.gcd`, `Nat.gcd_comm` and `Nat.add_comm` as reading only, so 01-06 may write `{{name …}}` for each while learners still write them only from 07-01, 02-02, 09-01, (not scheduled) and 07-02. `Nat.gcd_comm` has no registry entry yet (engine owner: register it; `./prove dev constructs` lists it as "not registered yet").
- **Ruling actions (DECISIONS/0006).** #3: done (above). #5: M10 is placed in 01-00 (`site/misconceptions/M10.json` and 01-00's `misconceptions` in `chapter.json`); chapter 01 now turns the placement fold into commit c with its M10 callout. #4 and #7: done. The 00-03 row is marked `reading_only: true`, and `def` is in 01-01's row (and `chapter.json`, front matter) with `reading_only: ["def"]`; 01-01 counts five constructs. The generated registry carries the mark (`readingOnly`) on those introductions only.

## Engine owner, owner rulings 0006 (2026-12-01)

**Owner ruling 0006 #4, engine applied (2026-12-01).** The reading-only mark of ruling 7 is read by the engine (see `open-05-integrator-requests.md`): `def` at 01-01 can be added with `"reading_only": ["def"]` on that row; learners and references then write `def` from 01-03 on (01-00 on the fast lane), while course text shows it from 01-01.

## Chapter actions (2026-12-01, chapter 01 fixer, round 3)

- **§8:** `{{name Nat.succ}}`, `{{name Nat.add}}`, `{{name Nat.add_comm}}` and `{{name Nat.gcd}}` replace the code spans at their first prose mention in 01-06. `Nat.gcd_comm` stays a code span: `node site/build.mjs` reports "unknown constant in {{name Nat.gcd_comm}}" because the constant has no registry entry (engine owner, as the integrator resolution says). Restore when it is registered: write `{{name Nat.gcd_comm}}` in 01-06 REASON ("Theorems have names too").
- **Ruling 0006 #5:** 01-00's `#check (twice)` fold is now commit c (choices: `Nat` with `misc=M10`, a placeholder (correct), `α` itself with the new local tag `check-shows-the-signature`), with `:::reveal c` (the pinned `ImplicitTwice` line) and the `:::misconception M10` callout after it, in the LAB beside reveals a and b. LAB step 3 now asks for commit c's line. The RECALL sentence names three COMMIT predictions. `node site/build.mjs` reports nothing for 01-00.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (verified): the reading-only mark is read (0006 #4, #7), and `Nat.gcd_comm` is registered (`generated/constructs.core.json`), so the 01-06 restore (`{{name Nat.gcd_comm}}`) can be applied by the chapter. No engine item open.
