<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-12-06 Engine, site and integrator requests from the 12-06 lesson builder

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine owner: §1, §3; site: §2, §3; integrator: §4). **Blocking: §1 and §3.** §1 blocks the definition of done of every audit item (`12-06-ex1`, `12-06-ex2`, `12-06-ex2m`, Gate 12 Part B and its twin) under `./prove check --all`; the items themselves work for learners (learner walk below). §3 blocks the site build's Essentials browser-version rule for the three audit items (§10.6). Recorded 2026-12-01 by the 12-06 lesson builder; §3 marked blocking by the round-1 fixer. Site requests resolved 2026-12-01 by the site owner (2, 3; a note under each).

## 1. `--reference` cannot pass an audit or answers item whose protected file uses the documented fields (engine owner)

**Evidence.** `tools/Prove/Audit.lean` documents the protected `VERDICTS.toml` as `verdict`, `evidence` (a list of accepted subcommands), optional `target` and optional `lesson`, and the protected `ANSWERS.toml` as `answer` (a string or a list) plus optional `lesson`. `./prove check <ID> --reference` (and so `check --all`) grades the protected file as if it were the learner's (`learnerAudit := if opts.reference then audit else …`), so every documented field fails a learner rule:

```text
./prove check 12-06-ex1 --reference
  syntax-lints: `pr2.target` is not a field of a verdict; keep `verdict` and `evidence` only
  syntax-lints: `pr2.lesson` is not a field of a verdict; keep `verdict` and `evidence` only
  hidden-checks: `pr2`: the verdict needs its evidence, the `./prove` command whose output shows it
./prove check 12-06-st --reference
  starter state: no answer yet; write one for accurate, left_out
```

The second line is a list `answer` read as empty (the 12-02 and 07-01 builders worked around it with single strings and no `lesson`, which loses the remediation link and the accepted variants). A protected `VERDICTS.toml` has no workaround: `evidenceFits` compares the subcommand with the list, so a single full command string never fits.

**What the chapter does now.** The protected files use the documented format. Each item was walked as a learner on a scratch copy (`./prove --root <scratch> check …`): the right verdicts with either accepted command give "goal met: every verdict matches the protected verdicts, each with its evidence command (3 pull requests)"; a wrong verdict names the PR and its lesson; `./prove axioms` as evidence for the unknown-constant PR is refused; the right answers to `12-06-st` give "goal met: every answer matches the protected answers (2 questions)" and wrong ones name the question.

**Request.** In reference mode, grade a learner file synthesized from the protected one: for each table, `verdict` and `evidence = "./prove <evidence[0]> <target or the item folder>"`; for answers, `answer = <answer[0]>`. Then `check --all` grades exactly what a correct learner writes.

## 2. Figure I39 in "Choose your branch" (site)

**Evidence.** `open-00-requests.md` §3: I39 (form `G`) is generated from `course.json` and is not drawn yet; `renderFigure` inlines only hand-drawn SVGs, and §3.6 rule 5 forbids drawing it by hand.

**What the chapter does now.** 12-06 lists I39 in its front matter (as 00-05 does) and shows the two branches and their capstones as a table at the start of "Choose your branch". Round 1: the table now says what you can do at the end of each branch and names `policy-engine` beside `stack-vm`, and the text says each path page shows the time a branch adds; the generated cost of a second branch and the I39 directive wait for this request.

**Request.** When I39 renders, the builder adds this directive after the first paragraph of "Choose your branch" (and keeps the capstone table, which says what each capstone builds):

```text
:::figure I39 caption="What you're looking at: the spine every learner takes, the two branches after it, each ending in its capstone, and Mastery after a branch." misread="the branches are separate courses"
```

**Site owner, 2026-12-01: resolved.** I39 renders (see `open-00-requests.md` §3); 12-06 can add its directive.

## 3. Browser versions of audit items (site and engine)

**Evidence.** `node site/build.mjs`: "12-06-ex1 is an Essentials warm-up item but has no .lean starter for its browser version (§10.6)", and the same for `12-06-ex2` and `12-06-ex2m`. An audit item's work is a `VERDICTS.toml` and two `./prove` commands on fixture files; `./prove axioms` and the statement lock do not exist in the playground.

**What the chapter does now.** No `{{live …}}` line for these three items.

**Request.** Exempt items whose solution mirror holds a `VERDICTS.toml` and no `.lean` file from the browser-version rule (AUTHORING §10.6 names Warm-up and Core items with a starter), or say what their browser version should be.

**Site owner, 2026-12-01: resolved.** An item whose solution mirror holds a `VERDICTS.toml` and no `.lean` is exempt from the browser-version rule; its card says it is an audit worked with `./prove` and has no browser version.

## 4. A local tag (integrator, record)

`axioms-before-build` was appended to `local_tags` in `chapters/12-honest-statements/chapter.json` for commit a of 12-06 ("`./prove axioms` first, before checking that the file builds"). Evidence for its truth line: `demos/AxiomsAfterError.lean` pins `#print axioms` after an unknown-constant error as `[sorryAx]`.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1:** **Resolved (canonical, blocking).** Under `--reference` and `check --all`, `gradeAudit` and `gradeAnswers` write the learner's file from the protected one (first accepted answer; verdict plus `./prove <first evidence> <target>`) and grade it, instead of reading the protected file as the learner's (`tools/Prove/Audit.lean`; selftest rows 220, 221). Every protected answers or verdicts file now checks itself.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
