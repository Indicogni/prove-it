<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-capstone-audit-tool Requests from the audit-tool capstone

Status: resolved 2026-12-09 ("Capstone applied (capstone fixer, reflect and audit-tool, 2026-12-09)"). Recorded 2026-12-09 by the audit-tool capstone builder; the verdict lines are in `AUDIT-LOG/audit-tool.

## 1. Integrator and engine owner: the metaprogramming rows, `initialize`, and name literals (blocking for part `tool`)

**Evidence.** `./prove check capstones/audit-tool/tool --reference` on the real tree: `Attr.lean` "goal not met … 2 failed checks" (construct `initialize`; construct `quotedName` for `` `audited ``), `Command.lean` "goal not met … 10 failed checks", every one check 12: `nestedAction` (`(← e)`) seven times, `doubleQuotedName` (``` ``False ```) once, `elab` twice. No fixture fails: the fixtures run once no file is in its starter state, and a failed one would be listed as a `hidden-checks` line. The item sets `search = true` (as gate 44 and `reflect` do), so no Lean API name is refused. On a scratch copy (`.prove-out/scratch/audit-tool/course`, deleted after the run) with rows added to `generated/schedule.constructs.json` (44-01 `(← e)`, ``` ``n ```, `m!`; 44-02 `elab`; 44-05 `initialize`), `./prove --root <copy> dev constructs`, and `` `audited `` spelled `Name.mkSimple "audited"` in the copy only: both files "goal met: pass", `Command.lean` with "hidden checks pass" (the eight fixtures).

**What the capstone does now.** The reference keeps `` `audited ``, the course style of chapter 44. Part `handoff` passes on the real tree today.

**Request.**
- Integrator: the rows of `open-44-requests.md` §1 and §11 (they cover `elab`, `(← e)`, ``` ``n ```, `m!`), and a row for `initialize` on both Mastery paths before the capstone step. No lesson teaches `initialize` as something a learner writes (45-03 and 45-04 name it as code that runs on import), so a row at 45-03 would make the schedule say a lesson introduces what it does not teach (AUTHORING §4.3; audit-tool review). The capstone's `BRIEF.md`, "What the lessons did not show you", is the text that introduces it. (Since 2026-12-09 that text is a `Deeper` fold of 45-03, "What an `initialize` line registers: an attribute", with the read-only `demos/InitializeAttr.lean`, which the capstone README names as required reading; the command elaborator has a fold of its own in 44-05. `BRIEF.md`'s section is now "Required reading, and what it leaves to you". A fold introduces no construct (AUTHORING §2.7), so the row stays keyed to the capstone step.) Two ways, for an integrator ruling: (a) a row keyed to the step `capstone-audit-tool` (today `split-check.mjs` refuses a row whose lesson is not a chapter lesson, so the CI owner would extend it), or (b) a short section in 44-05 that registers a tag attribute with `initialize` in a module and imports it, with its CURRICULUM line, and the row there.
- Engine owner: the registry entry for `quotedName` and its row (`open-44-requests.md` §1a lists it at 44-03).

**Restore step** when they land: `./prove check --capstone audit-tool --reference` (expect "capstone-audit-tool: passed"), then append "Capstone applied" here.

## 2. CI owner: attacks on a module item have files in folders (blocking for the part's attacks in CI)

**Evidence.** `scripts/ci/gate-attacks.mjs` copies the top-level files of an attack folder over the starter (`ls(dir).filter(… !isDir(…))`, then `join(copy, x.target, n)`). A `meta = "module"` item's files sit in folders (`Audit/Attr.lean`, `Audit/Command.lean`), so an attack folder holding `Audit/…` copies nothing, the starter stays in place, and the run reports "starter state: as shipped", which the script counts as an attack that was not refused. An attack must also hold both files: an item with one file in its starter state is "not met" whatever the other file does, so a one-file attack would be refused for the wrong reason.

**What the capstone does now.** The part's 16 attacks (11 wrong tools, 5 cheats, each with both files and a `WHAT.md`) are in `solutions/capstones/audit-tool/tool/attacks/{mutants,cheats}/`, where the script does not look, so CI stays green. The builder ran each one on the scratch copy of §1 and recorded the refusal reasons in `AUDIT-LOG/audit-tool.md`. The hand-off part's 9 attacks are in the usual place and pass `node scripts/ci/gate-attacks.mjs --only capstone-audit-tool` ("9 attacks run, … 0 failed").

**Request.** Copy an attack folder's files recursively, each to the same relative path under the target, and restore them the same way. Then the capstone moves `tool/attacks/mutants` to `tool/mutants` and `tool/attacks/cheats` to `tool/cheats` (and updates the last paragraph of `capstones/audit-tool/README.md`). While §1 is open, every tool attack is also refused on check 12 in the real tree.

**Applied** (master fixer, 2026-12-09): `gate-attacks.mjs` copies an attack's files at any depth (`filesUnder`); the attacks moved to `tool/mutants/` and `tool/cheats/`; the README names the new folders. Only the audit-tool attacks had subfolders, so no other attack changed.

## 3. Engine owner: an optional argument in a command's signature (not blocking)

**Evidence.** On the scratch copy of §1, `elab "#audit" n:(ppSpace ident)? : command => …` was refused: "`(ppSpace ident)?` is not part of the course yet, so it cannot be used here (construct `stx_?`)". The parts of a signature (`n:ident`, `: command`) are judged with the command (`Grade.metaHolderKinds`); the optional `(…)?` and `ppSpace` are not.

**What the capstone does now.** The reference declares two `elab` lines, one with `n:ident` and one without. `BRIEF.md` asks for the two lines and says that the grader does not accept the `(…)?` of a signature yet (it used to offer the optional argument as a third form, which check 12 refused: audit-tool review).

**Request.** Judge `stx_?`, `stx_*`, `stx_+`, `ppSpace` and the other syntax combinators of a signature with the command that holds them.

## 4. CI owner: pin the reply's run against the first draft (not blocking)

**Evidence.** `./prove ai-check capstones/audit-tool/impl/agent-handoff/WindowLib.lean --against capstones/audit-tool/templates/CONTRACT.lean` ends "ai-check: 1 problem; the file does not meet the contract", with one `statement-lock: statement was changed` line for `WindowLib.inWindow_mono`. `scripts/ci/handoff-replies.mjs` pins the policy-engine and stack-VM replies only.

**Request.** Add `{ reply: 'capstones/audit-tool/impl/agent-handoff/WindowLib.lean', against: 'capstones/audit-tool/templates/CONTRACT.lean', line: 'ai-check: 1 problem' }`. `handoff/README.md` step 3 relies on it. The protected `VERDICTS.toml` names the tightened contract as `reference_against`, so `--reference` and `check --all` rerun the run that decides the verdict.

**Applied** (master fixer, 2026-12-09), with the full last line (`ai-check: 1 problem; the file does not meet the contract`). The pin now also guards handoff mutant M9: the protected `shows` requires a statement-lock line naming `before_not_inWindow`, which only a tightened contract prints.

## 5. Engine owner: the name of the `native_decide` axiom (not blocking, recorded)

**Evidence.** The fixture `Axioms.lean` audits a theorem proved by `native_decide`. Elaborated by `lake env lean`, its axiom is `AxiomsFixture.by_native._native.native_decide.ax_1_1`; elaborated by `prove-worker`, which runs the fixtures, it is `…ax_1`. The fixture pins the worker's name.

**What the capstone does now.** Nothing more: the grader always runs fixtures in the worker, and CI's `--reference` run fails at once if the name changes.

**Request.** None, unless the worker's elaboration options change; then regenerate that fixture's expected report from the worker's output.

## 6. Engine owner: `initialize` in `Audit/Attr.lean` only (not blocking)

**Evidence.** AUTHORING §7.9 relaxes `initialize` for `meta = "module"` "in `Audit/Attr.lean` only". `Grade.Lint.judgeLine` relaxes it in every region with no locked statement (`moduleInit`), so an `initialize` in a region of `Audit/Command.lean` passes check 3. It gives no power the one in `Attr.lean` does not have (both run when a fixture imports the modules).

**What the capstone does now.** `BRIEF.md` states the rule: `initialize` for the one line that registers the attribute, in `Audit/Attr.lean`; it does not claim that the grader refuses it elsewhere.

**Request.** Either scope `moduleInit` to the first item module (the one no other item module imports), or amend AUTHORING §7.9 to "in a region with no locked statement". Then add a cheat if the engine refuses it.

## 7. Engine (applied by the master fixer, 2026-12-09): the fixtures' pins are compared outside the learner's process

**Evidence** (audit-tool review, adversarial reader, on the pin with modules compiled by the worker): one line in region `s9`, `elab docComment "#guard_msgs" " in" command : command => pure ()`, declared a second `#guard_msgs` that did nothing; with a do-nothing tool, all eight fixtures elaborated with no error, so "hidden checks pass". A command that read the fixture's text through the command context's file map and logged the doc comment above its own line passed too, without naming any denied constant. Both reproduced on `.prove-out/scratch/audit-tool-fix/` (C6 passed the previous engine).

**Applied.** `Prove.stripPins` blanks each `/-- … -/ #guard_msgs in` of a fixture, line for line, before the worker runs it; `Prove.moduleFixtures` compares the messages of each guarded command's lines with its pin from outside (whitespace collapsed, as `#guard_msgs (whitespace := lax)`), and fails on an error or a `sorry` elsewhere as before. A fixture keeps its `#guard_msgs` lines in the repository, so it still reads (and runs in an editor) as a Lean test file. Cheats C6 (`elab` on `#guard_msgs`) and C7 (the file-map copier) are recorded; `constructs_deny` also lists the usual names for reading a file or running a program. `tools/ARCHITECTURE.md` row 7 says so. What remains, and `BRIEF.md` says it: the fixtures are in the learner's clone, so a tool can still read them from disk by a route no name covers.

## Integrator resolution (Mastery fixes, 2026-12-09)

§1: `initialize` has a row keyed to the step `capstone-audit-tool` (option (a)); `split-check` accepts a row whose lesson is a capstone step of `site/paths.json`. With the 44 rows, `./prove check --capstone audit-tool --reference`: passed (handoff, tool). §3 and §5 are the engine owner's.

## Capstone applied (capstone fixer, reflect and audit-tool, 2026-12-09)

§1: with the chapter 44 rows, `./prove check --capstone audit-tool --reference` prints "0 in starter state, 5 passed, 0 not met", "capstone-audit-tool: passed (handoff, tool; …)"; starters "5 in starter state". The row of the step `capstone-audit-tool` now also lists `elab` (its command form) and `` `n `` (`` `audited ``), the constructs the capstone writes for the first time in a graded file, beside `initialize`. Workaround dropped: the reference (and every tool attack copied from it) writes `throwError (…)`, the course style of 44-02, instead of `Lean.throwError (…)`; `HINTS.md` part `tool` hint for `audit` likewise.

§6 applied (first option, as a key): `check.toml` key `initialize_in = ["Audit/Attr.lean"]` (`meta = "module"` only, `Common.CheckToml`); check 3 relaxes `initialize` only in the files it names (`Grade.Lint.judgeLine` `initOk`, set by `Prove.checkFile`). AUTHORING §7.8 key table and §7.9 name the key; `BRIEF.md` says the grader refuses `initialize` in `Audit/Command.lean`. Cheat `tool/cheats/C8` (a second `initialize` in region `s9` of `Command.lean`) is refused: "syntax-lints: graded files may not use `initialize` … (line 206)", on `Command.lean` only; selftest row 348 plants the same on the selftest item `44-05-ex1`, which now names `initialize_in` too.

## Engine owner triage (Phase 5 fixes, 2026-12-09)

- §3 (an optional argument in a signature): **already covered** by `Grade.metaSubKind` since the Mastery integrator round (`stx_?`, `stx_*`, `stx_+`, `«stx…»` and every `Lean.Parser.Syntax.*` node, which holds `ppSpace`, are judged with the command that holds them). The capstone's `BRIEF.md` may offer `(ppSpace ident)?` again once its builder confirms it on the scratch copy; not re-run here.
- §5 (the `native_decide` axiom name): **no engine action**; recorded. CI's `--reference` run fails at once if the worker's name changes.
- §6: applied earlier (`initialize_in`).
