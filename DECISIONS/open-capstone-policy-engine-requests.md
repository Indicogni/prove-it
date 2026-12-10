<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Open: requests from the policy-engine capstone build

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (§1, §3 to §6); §2 resolved 2026-12-02 by the fixer round. Filed 2026-12-02 by the policy-engine capstone builder (builder agent); §5 and §6 added by the fixer (builder agent). None is blocking: the capstone passes `./prove check --capstone policy-engine --reference` on the repository, and each request below has a workaround in place. The build record is `AUDIT-LOG/policy-engine-capstone.md`.

## 1. gate-attacks and parts with several graded files

**Evidence.** `scripts/ci/gate-attacks.mjs` counts an attack as refused only when the output has "goal not met" (or "not passed yet", "starter state") and no line starting `goal met: pass`. In a part with a Lean file and answer files (`handoff/`: `SliceSpec.lean`, `VERDICTS.toml`, `ANSWERS.toml`), an attack that pairs the reference Lean file with a wrong verdict prints, for `SliceSpec.lean`, "goal met: pass, checked by the kernel …" and, for `VERDICTS.toml`, "goal not met: expected pass, got 1 failed check" with "`handoff`: this verdict does not match the evidence; …". The script would report that attack as not refused.

**What the capstone does now.** As in the essentials capstone's audit part, each answer-file attack (`solutions/capstones/policy-engine/handoff/cheats/C5` to `C9`) ships only the wrong `.toml`, so the Lean file stays in its starter state and the attack is refused, partly for that reason. The discriminating form (reference Lean file plus the wrong answer file) was run by hand on a scratch copy; each is refused by the answer check alone, and the AUDIT-LOG quotes the lines.

**Request (CI owner).** Judge an attack per graded file: refused when some file of the part prints "goal not met" (or the part's set line says not passed), whatever the other files print. Then the capstone's cheats can carry the reference Lean file too.

## 2. The `--against` argument of a verdict's evidence

**Evidence.** The protected `VERDICTS.toml` of `handoff/` holds `evidence = ["ai-check"]` and `target = "impl/agent-handoff/PolicySlice.lean"`. The grader compares the command and the target. In this hand-off the deciding run is `ai-check` against the learner's own, tightened contract; the same command against the first draft (`templates/CONTRACT.lean`) prints "ai-check: no problems found". A learner who writes `reject` with the draft as `--against` passes the verdict check.

**What the capstone does now.** `handoff/README.md` step 6 asks for both runs and says that the difference between them is what the contract caught; `RUBRIC.md` (evidence) and `MEMO.md` ask the learner to say why the run against the draft was not enough.

**Request (engine owner).** Optional: a protected `evidence_not = ["--against capstones/policy-engine/templates/CONTRACT.lean"]`, or a per-entry list of refused argument substrings, so that the run that shows no problem cannot stand as evidence for a reject.

**Resolution (2026-12-02, fixer round).** The engine now reruns an `ai-check` evidence command when the protected entry has `shows` (`tools/Prove/Audit.lean`, `evidenceShows`, added for the stack-VM capstone): the target and the learner's own `--against` only, and one line of the output must hold every string of `shows`. The protected `VERDICTS.toml` of `handoff/` now has `shows = ["statement-lock:"]` and `reference_against = "solutions/capstones/policy-engine/handoff/contract/CONTRACT.lean"` (the draft tightened with `authorize_slice`, sidecar `expect = "sorry"`). A reject with `ai-check` against the draft, or with no `--against`, is refused ("the grader ran it again, and its output does not show what decides this verdict"); cheats C10 and C11 record both. `handoff/README.md` step 7 and "What is graded" say that the grader reruns the command.

## 3. Figures on capstone pages

**Evidence.** `site/build.mjs` renders a capstone's `README.md`, `BRIEF.md`, `RUBRIC.md` and part READMEs with `renderDoc`, which passes no `figure` callback, so `:::figure` there reports "figures are not available here". Capstones also have no `figures.json` register.

**What the capstone does now.** The two pictures the capstone needs are tables: the decision table (`README.md`, "The policy language in one page") and the table of wrong engines against rules (`engine/README.md`, step 4).

**Request (site owner).** Optional, for a later release: a figure register for `capstones/` and the `figure` callback in `buildCapstones`, so that a capstone can show, for example, the hand-off loop of figure I94.

## 4. The leading-dot constructor (`dot-ctor`)

**Evidence.** `tools/registry/constructs.core.json` has the entry `dot-ctor` (`Lean.Parser.Term.dotIdent`), and no schedule row introduces it; check 12 refuses `.permit` in a learner region with "`.permit` is not part of the course yet, so it cannot be used here (construct `dotIdent`); write the full name `Authz.Effect.permit` instead of `.permit`". `DECISIONS/open-22-construct-rows.md` records the same refusal for `.seq`.

**What the capstone does now.** Every file writes constructors in full (`Effect.permit`, `Decision.deny`, `Cond.always`), supplied code included, and `BRIEF.md` tells the learner to do the same.

**Request (integrator).** None new: this joins the chapter 22 note. If a row lands, the capstone's files may keep the full names.

## 5. The branch capstone's hand-off answers a course-written draft (owner ruling needed)

**Evidence.** Owner ruling 0006 #18 and CURRICULUM §4.12 ("AI handoff step") say that the learner hands their own `CONTRACT.lean` to the agent, and that "the learner's own contract" holds for the branch capstones; the Essentials exception (a course-written contract, because a canned reply can answer only a contract that exists when the course is built) is written for the Essentials capstone only. In this capstone the canned reply under `impl/agent-handoff/` answers the course-written first draft, `templates/CONTRACT.lean`. The reason is the one the Essentials exception gives, and it holds for every capstone whose reply is canned: no fixture can answer a contract the learner writes later. The deviation was recorded only as builder note (1) in `AUDIT-LOG/policy-engine-capstone.md`.

**What the capstone does now.** The learner copies the draft into their private folder, tightens it with what `SliceOk` taught them, and runs `./prove ai-check` on the reply against both the draft and their copy (`handoff/README.md` step 6). The graded verdict must rest on the run against a contract that catches the reply: the grader reruns the evidence command (§2). The stack-VM capstone does the same with its own template.

**Request (owner).** Rule on the reading for branch capstones, and amend ruling 0006 #18 and CURRICULUM §4.12 to match. Proposed wording: "A canned reply can answer only a contract that exists when the course is built, so in every capstone the reply answers a course-written contract. In the Essentials capstone the learner audits that contract and its reply. In a branch capstone the course-written contract is a first draft: the learner tightens it into their own `CONTRACT.lean` and judges the reply with `./prove ai-check --against` both, and the graded verdict rests on the run against their own."

## 6. The AI taxonomy has no definition source

**Evidence.** AUTHORING §4.11 says "`ai/TAXONOMY.md` defines each with an example", and the repository has no `ai/` folder. The tags live in `site/site.json` (`ai_tags`) and the reference page lists them without definitions. Each capstone hand-off defines the tags it shows in its own README table, and the two branch capstones defined `soundness-only` in different words.

**What the capstone does now.** `handoff/README.md` defines `soundness-only` in a wording that covers both capstones' readings ("a statement that the code never does something wrong, offered as one that it does its job"), says that the table holds only the tags likely to be in question, and points to the reference page for every tag.

**Request (integrator).** Write `ai/TAXONOMY.md` (or definitions in `site/site.json`) as the one source, render it on the reference page, and generate the capstones' tag tables from it.

## Site owner, 2026-12-02 (branch round): resolution

§3 landed: see `open-capstone-stack-vm-requests.md` §5 (figure register under the capstone folder, `:::figure` on capstone pages).

## Integrator, branch fixes (2026-12-02)

§1: `gate-attacks.mjs` judges a part with several graded files refused when any of them is not met, and the new `referenced-items.mjs` check runs in CI. §5: ruled in `DECISIONS/0007-owner-rulings-branches.md` #1 (0006 #18 and CURRICULUM §4.12 amended). §6: `ai/TAXONOMY.md` is the one source of the tags (meaning and example each); the reference page renders it, and `node scripts/ci/taxonomy.mjs` generates the tag tables of all four capstones from it (CI checks them); this capstone's own reading of `soundness-only` sits after its table.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §2 done (verdict `shows`, `reference_against`). No engine item open.
