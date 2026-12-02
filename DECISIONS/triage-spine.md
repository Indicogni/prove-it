<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Triage of the open DECISIONS files after the spine build

Recorded 2026-12-01 on branch `v2`. Every `DECISIONS/open-*.md` file not marked resolved was read and split into its requests. Files whose status line says resolved in full (`open-00-self-ref-def-crash`, `open-01-stepper-model-format`, `open-02-00-termination-crash`, `open-02-03-hidden-after-termination`, `open-04-04-gate-leak-false-match`, `open-05-axiom-message`, `open-05-gate-ctoridx`, `open-05-lab-source-docstrings`, `open-05-tree-dead-end`, `open-05-tree-hypotheses`, `open-05-01-registry-links`, `open-05-02-registry-name-lookup`, `open-05-04-site-registry-keys`, `open-05-06-engine-and-site`, `open-05-integration`, `open-05-library-constants`) are left out, except for a sub-part that the file itself marks open. Each request has one owner:

- **engine**: `tools/**`, including the registry sources, the message-kind probes and `my-proofs-template/`.
- **site**: `site/**`.
- **integrator**: global data: `generated/schedule*`, the registry schedule rows, `site/paths.json`, `site/misconceptions/`, recall wiring, short URLs, the CURRICULUM and AUTHORING data tables. Global repository files (`.gitignore`, `NOTICE.md`, `START.md`, `.github/`, `scripts/ci/`) are listed here too, with the CI owner named where one applies.
- **chapter**: a content change in one chapter, checkpoint or capstone. This includes Mathlib live-link files, which need the math package built.
- **owner-decision**: a change to a binding rule, or a ruling the owner must record.
- **obsolete**: already done, checked against the code or by running the command.

A row marked "duplicate" points at the canonical row for the same change. Do the work once.

## Verification run for this triage

- `node site/build.mjs`: 32 errors, 14 warnings. Chapter 01: cap and front-matter errors. Chapter 02: front matter and caps. 03-02, 06-04, 09-06: comma and bracket tokens. Chapter 06: 20 `unknown constant {{name …}}` errors.
- `./prove dev constructs --check`: 35 tokens "registered, waiting for a schedule row" (the operators, `true`/`false`, term `rfl`, the 02 constructors and others) and 19 "not registered yet".
- `node scripts/ci/split-check.mjs`: 24 inconsistencies. These are proposals waiting for promotion: 01, 06, 07, 09 and 10 constructs; I9 placements 06-01 and 08-01; `split` at 09-03.
- `generated/lean-kinds.json` has none of the 26 message kinds requested by chapters 07 to 12.
- `./prove check --checkpoint 1`, `--capstone essentials` and `--sandbox` each print "not implemented yet".
- `./prove check 00-ai1 --reference` still prints "every hypothesis used" and "the 00-05 policy".
- `tools/Prove/Check.lean` (lines 668-671) still grades the protected `ANSWERS.toml`/`VERDICTS.toml` as the learner file under `--reference`.
- `tools/Grade/Policy.lean` (`tacticProblem`) still applies `tactics_deny` by entry id only.
- `.gitignore` has no `NOTES.md` entry, `NOTICE.md` has no JuliaMono entry, and `.github/CODEOWNERS` does not exist.
- The `my-proofs` template example and its lakefile comment are unchanged. Built lesson titles show backticks literally.

## Counts

| Owner | Requests | Blocking |
|---|---|---|
| engine | 149 | 15 |
| site | 68 | 15 |
| integrator | 93 | 35 |
| chapter | 44 | 4 |
| owner-decision | 26 | 2 |
| obsolete | 31 | 0 |
| total | 411 | 71 |

The blocking work comes down to five changes:

1. **Schedule rows** (integrator, with engine registry entries for the constants that are not registered yet). They unblock chapters 01 to 12, CP2 and the Essentials capstone. Every row must also name the fast-lane lessons 01-00 and 02-00.
2. **A quote-aware front-matter parser** (site and engine), or a respelling of the affected tokens (integrator).
3. **A construct cap counted from the registry `counts` field** (site). The fast-lane exemption is a separate owner decision.
4. **`--reference` for protected answer and verdict files** (engine).
5. **The checkpoint and capstone commands** (engine).

One owner ruling also blocks: `split` at 09-03 (`open-09-registry.md`).

## engine (149)

| Blocking | File | Section | Request |
|---|---|---|---|
| yes | `open-02-01-front-matter-constructs.md` | Request (engine) | The same quote-aware flow lists in tools/Common/FrontMatter.lean, which also refuses or cuts scalars starting with @, >, a backtick or ' #'. |
| yes | `open-02-registry.md` | Engine entries | Still unregistered: Option.bind, do-doMatch, do-doNested and do-doPatDecl (02-06), and the #check-card constants Int.ofNat, Int.negSucc, Add, Mul, BEq, Repr, ToString and Hashable. Verified absent from tools/registry. |
| yes | `open-06-integrator-requests.md` | A (registry) | Registry entries and #check demo regions for those 12 chapter 06 constants; none is in tools/registry. |
| yes | `open-07-integrator-requests.md` | §3 (registry) | Registry entries and demo regions for the §3 constants (Nat.mul_one, Nat.add_assoc and the others are absent from tools/registry). |
| yes | `open-09-registry.md` | §2 (registry) | Registry entries and demo regions for the §2 constants and «term_∈_». None is in tools/registry. |
| yes | `open-10-integrator-requests.md` | §1 (registry) | Registry entries for the §1 constants (DecidableEq, List.Perm.cons and Nat.gcd are verified absent). |
| yes | `open-11-construct-rows.md` | Rows (registry) | Registry entries for ite_eq_left, ite_eq_right, Nat.dvd_mul_left, Nat.mod_lt, Nat.dvd_add, Nat.dvd_mul_*_of_dvd and the rest (verified absent). |
| yes | `open-11-gate-requests.md` | §3 | In a starter, a syntax-lint finding inside a -- @shipped region should count as a policy failure, not a frame failure (11-ai1 as designed). |
| yes | `open-12-01-vacuity-and-answers.md` | §2 | Answers under --reference. Duplicate of open-12-06 §1; it blocks check --all for 12-01-st, 03-st, 04-st, 05-st and 06-st. |
| yes | `open-12-06-requests.md` | §1 | Canonical: under --reference (and check --all), synthesize the learner file from the protected VERDICTS.toml and ANSWERS.toml (first accepted evidence plus target; first answer) instead of grading the protected file as the learner's (Check.lean:668-671). Duplicates: 07-*, 10, 11 and 12 answers files. |
| yes | `open-12-gate-requests.md` | §2 | --reference on the protected VERDICTS.toml. Duplicate of open-12-06 §1; it blocks 12-gate and 12-gate-twin --reference. |
| yes | `open-12-gate-requests.md` | §3 | An outcome 'survives <spec>' for a review whose flaw is a surviving mutant. 12-review's starter is 'not as expected' today. |
| yes | `open-CP1-engine-requests.md` | §1 | Canonical: ./prove check --checkpoint N [--twin], checkpoint item IDs and kinds, path and file grading, progress/hint IDs, the policy lesson, inclusion in check --all, dev gen and dev vacuity, and selftests. It still says 'not implemented yet'. |
| yes | `open-CP2-requests.md` | §1 | Checkpoint IDs and ./prove check --checkpoint 2 [--twin]. Duplicate of open-CP1-engine §1. |
| yes | `open-capstone-essentials-engine.md` | §1 | ./prove check --capstone essentials: grade each part through checkItem, with a pass rule (audit, plus sort or sums; for example capstone.toml), the policy path set of paths containing the capstone, progress 'capstone-essentials', and remediation. It says 'not implemented yet' today. |
| no | `open-00-kernel-bypass-free-file.md` | Request 1 | Free-file ./prove check and ./prove axioms: warn when a file imports Lean (or anything outside Init/Std) or sets a debug.* option. No such warning exists in tools/ today. |
| no | `open-00-kernel-bypass-free-file.md` | Request 2 | Run the clean-process kernel replay (check 6) on free files. When it lands, chapter 00-04 rewrites the sentence 'a check of a file on its own does not check its proofs a second time'. |
| no | `open-00-requests.md` | §23 | Grade AI items (and reviews) under the item's own README lesson, not the chapter's last lesson. 00-ai1 still reports the 00-05 policy, though its lesson is 00-04. |
| no | `open-00-requests.md` | §5 ext (hypotheses) | Pass line: leave out 'every hypothesis used' when the locked statement has no hypothesis binders. ./prove check 00-ai1 --reference still prints it. |
| no | `open-00-requests.md` | §6 | A normalised ./prove doctor sample (generated/out/engine/doctor.txt) for :::expected. Before chapter 30, the Mathlib line should say 'not needed until 30-01'. |
| no | `open-00-requests.md` | §7 (message) | Policy lines should print the registry key and its reading, not the syntax-kind name (for example «term-_»). Same request as open-01-engine-messages §1. |
| no | `open-01-06-construct-count.md` | §2 | Record eval and line facts for an anchored #eval nested in 'open … in' (and 'set_option … in'). |
| no | `open-01-engine-messages.md` | §1 | Policy lines print the registry key and reading ('construct ≤, read "at most"') instead of «term_≤_». Keep the kind name in the raw log. Canonical for this message family. |
| no | `open-01-engine-messages.md` | §2 | For def items, say 'write it from what the course has introduced' and 'your part of its definition', not 'prove the step'. Same as open-02-requests §8; Policy.lean:297 still says 'prove the step'. |
| no | `open-01-engine-messages.md` | §3 | Hidden-check failures: drop 'line N of the hidden checks' from the learner-facing line, and name the GAP of the evaluated definition. |
| no | `open-01-engine-messages.md` | §4 | Leave out the 'axioms: none' clause, or print 'no theorem', when the file or item declares no theorem. |
| no | `open-01-engine-messages.md` | §5 | dev gen should accept by-name skill checks (constructs_deny_by_name, names_used, tactics_require, term_only) on any declaration of the challenge, not only on locked or kills theorems. 01-04-ex1 then restores its by-name checks. |
| no | `open-01-engine-messages.md` | §6.1 | A per-exercise constructs_deny_reason string in check.toml, printed once after the denied lines. |
| no | `open-01-engine-messages.md` | §6.2 | One policy line per source span, listing every overlapping denied kind on that line. |
| no | `open-01-engine-messages.md` | §6.3 | Never print 'not part of the course yet' for a construct introduced on the viewer's path at or before the item's lesson. A constructs_deny refusal should say 'not allowed in this exercise'. |
| no | `open-01-review-let-policy-hint.md` | Request | Suggest an alternative construct only when it is introduced at or before the item's lesson. termAlternative still suggests have (04-04) at 01-06. |
| no | `open-02-06-do-requests.md` | §3 | Optional: FrontMatter scalar accepts items starting with > & * \| ! % @ or a backtick inside a flow list. Or document the quoting in AUTHORING §7.3. |
| no | `open-02-generated-instance-tree.md` | Request (engine) | Extract an abridged instance-search tree from a pinned 'set_option trace.Meta.synthInstance true in #synth' block. |
| no | `open-02-overlay-test-lines.md` | Request | Accept added #eval, #guard, #check, #print and anonymous example lines outside the GAPs, and grade the file with them removed. |
| no | `open-02-requests.md` | §10 | './prove notes 02 --help' writes NOTES.md. Treat --help and unknown flags as a usage error that writes nothing; cmdNotes ignores extra args. |
| no | `open-02-requests.md` | §12 | A 'catch-all' constructs_deny for a bare-variable match pattern, or a switch that fails on unused pattern variables in learner definitions. |
| no | `open-02-requests.md` | §8 | In definition bodies, end the policy message with 'write it with what the course has introduced'. Duplicate of open-01-engine-messages §2. |
| no | `open-02-requests.md` | §9 | forbid_local should apply to learner definitions, or an ineffective forbid_local key should be reported as a check.toml problem. |
| no | `open-03-03-decide-deny-message.md` | Request | Canonical: with tactics_deny = [decide], the policy reports 'introduced in 23-05' through the decide-kernel entry of the same kind. When any entry of the kind is denied, say 'not allowed in this exercise'. tacticProblem still filters by id only. Same as 06-04, 09-02, 10-01 §4 and 10-engine §5.2. |
| no | `open-03-engine-requests.md` | §4 | Overlay: accept a trailing ' by' appended to the header line before a GAP, or say in the message to put 'by' at the start of the region. |
| no | `open-03-engine-requests.md` | §5 | Use one column base in the 'elaborated:' summary and in Lean's diagnostic line (1-based vs 0-based today). |
| no | `open-03-integrator-requests.md` | §1 (message) | Failing the rows, refusing the constants rfl or trivial should say 'write by rfl' or 'write by trivial'. Same as open-09-term-rfl. |
| no | `open-03-witness-message.md` | Request | Canonical: when a theorem a witness uses failed to elaborate, say 'not checked: X has an error (see above)', not 'still contains sorry'. Same as 10-engine §5.9 and CP2 §15. |
| no | `open-04-engine-messages.md` | §1 | The statement-lock line should name the line of the theorem keyword, not the doc comment's first line. |
| no | `open-04-engine-messages.md` | §3 | Fold the linter's Hint and Note lines, print warnings after the verdict, or suppress the warning for hypotheses that 'off' names. |
| no | `open-04-engine-messages.md` | §4 | Keep distinct ?m holes distinct after normalisation (?m.1, ?m.2 numbered by first appearance). |
| no | `open-04-engine-requests.md` | §2 | A several-name intro makes an extra step in the generated states; fold it into its parent step. |
| no | `open-04-engine-requests.md` | §3 | Pretty-printer width: ./prove uses 100 columns, the editor 120. Set format.width = 100 in the root lakefile leanOptions (none there today), or document the 100-column rule. |
| no | `open-04-my-proofs-template.md` | Request from chapter 01 | my-proofs-template/core/MyProofs.lean still uses ∃, ⟨⟩, unfold and omega. Use a 01-05-readable example (double, #guard, decide). 01-05 then drops '(it uses notation from later chapters)'. |
| no | `open-04-policy-shifted-lines.md` | Request | Police only the lines the learner wrote (a line diff against the starter), not starter positions, so an inserted line does not turn a supplied statement into learner text. |
| no | `open-05-gate-leak-lint.md` | Remaining | Extend the gate-leak scan to exercises/ and solutions/…/exercises (fences copied from exercises are not covered). Same as open-10-engine §5.5. |
| no | `open-05-readme-times.md` | Engine half | Render chapters/NN/TIMES.md from generated/times.json in dev gen, stale-checked by --check, so READMEs can link per-lens times. |
| no | `open-06-04-deny-shares-kind.md` | Request | Denying an id should deny every entry of the same kind (decide/decide-kernel). Duplicate of open-03-03. |
| no | `open-06-cases-with-equation.md` | Request | Check 12 should classify 'cases h : e', 'rcases h : e' and 'match h : e' as the 40-02 form, not plain cases. |
| no | `open-06-gate-either-verdict-line.md` | Request | When an either item fails a check that is not about either, the headline should name that check ('got N failed checks'), not 'refuted <untouched slot>'. CP1 §6 asks the same. |
| no | `open-06-names-used-elaborated.md` | Request | Count names_used on the elaborated term with unused 'have's dropped, not on the syntax. |
| no | `open-07-01-answers-reference.md` | Request | --reference reads the protected ANSWERS.toml as the learner's file (Check.lean:671), so lists and 'lesson' fail. Duplicate of the canonical open-12-06-requests §1. |
| no | `open-07-02-construct-count-and-answers.md` | §2 | Protected ANSWERS under --reference. Duplicate of the canonical open-12-06 §1. |
| no | `open-07-03-answers-reference.md` | Request | --reference should check the protected answers file itself. Duplicate of the canonical open-12-06 §1. |
| no | `open-07-04-answers-reference.md` | Request | Duplicate of the canonical open-12-06 §1. Restore answer = ["c", "C"] and lesson = "07-04" afterwards. |
| no | `open-07-engine-requests.md` | §1 | Message kinds rewrite-no-occurrence, rewrite-motive, rewrite-invalid-argument, change-failed, calc-invalid-step and intro-failed. Or let 'error unclassified <regex>' match an empty kind. All are verified missing. |
| no | `open-07-engine-requests.md` | §2 | tactics_deny_by_name (for example 'omega' in Gate 07 part A only). |
| no | `open-07-engine-requests.md` | §3 | Proof Theater steps for calc: one step per link, carrying its anchor and label, and no steps for 'by' nodes or bare lemma terms. |
| no | `open-07-engine-requests.md` | §4 | The policy message for 'rw … at' should name the form's own lesson and the path that skips it, as it does for funext. |
| no | `open-07-engine-requests.md` | §5 | For a real library lemma that is not registered, say 'is a real lemma, but this item asks you to use only what the course has introduced'. |
| no | `open-07-gate-answers-reference.md` | Request | Grade the protected ANSWERS.toml as the protected side under --reference, optionally checking a goal answer against a named generated state. Duplicate of open-12-06 §1. |
| no | `open-07-gate-answers-reference.md` | Round 1 | Answer comparison: strip a trailing -- comment, map <- to ←, and say 'the same term; write it as Lean prints it' for printed-form variants. |
| no | `open-07-live-core-items.md` | Request | dev gen: write live.json entries for Core-track Warm-up and Core exercises too (07-03 and 07-04 items are absent). |
| no | `open-07-registry-rwa.md` | Request | Fix the rwa, rw and rw-at registry text: rwa … at h closes the goal with the rewritten h; the failure message is 'Did not find an occurrence of the pattern'. generated/tactics.core.json is unchanged. |
| no | `open-08-03-goal-tree-case.md` | Request (engine) | Link the goal that a 'case … =>' or an induction/cases '\| ctor =>' alternative focuses on to the goal it renames, so that the inner steps hang under the case. open-09-tree-case-blocks asks the same. |
| no | `open-08-engine-message-kinds.md` | Request | Kinds induction-nested, rewrite-invalid-argument, invalid-alternative, alternative-missing, clear-failed and rewrite-equations-failed. All are verified missing. |
| no | `open-08-engine-requests.md` | §1 | dev facts should delete, or report under --check, any generated/out and generated/states files whose source .lean is gone. |
| no | `open-08-engine-requests.md` | §2 | Refuse library constants by name (constants_deny), or add hypotheses_used = { thm = ["ih"] } checked on the elaborated term. |
| no | `open-08-predict-lesson-macro.md` | Request | The PREDICT generator should expand {{lesson NN-LL}}, or dev gen --check should flag it. The PREDICT-ANSWERS.md of chapters 01, 04, 06, 10 and 11 still hold raw {{lesson. |
| no | `open-09-02-deny-decide-message.md` | Request | Denied decide reported as 'introduced in 23-05'. Duplicate of open-03-03. |
| no | `open-09-06-run-output.md` | Request | Record a program run as a generated fact: a run.toml with exe, stdin and exit code, built by dev facts --env, quotable with {{output}}. |
| no | `open-09-06-template-comment.md` | Request | Fix the my-proofs template export/lakefile.toml comment: it still says root = "MyProofs.Main"; make it generic (X.lean is the module MyProofs.X). Same as open-09-integrator §5. |
| no | `open-09-engine-requests.md` | §1 | Check 8: compare definition values up to proof irrelevance, so that a decreasing_by GAP passes. |
| no | `open-09-engine-requests.md` | §2 | Kinds termination-unproved, decide-stuck, unfold-failed, not-monotone, index-unproved and partial-uninhabited. All are verified missing. |
| no | `open-09-integrator-requests.md` | §5 | Template lakefile comment. Duplicate of open-09-06-template-comment. |
| no | `open-09-term-rfl.md` | Request | When check 12 refuses the constant rfl, add 'write by rfl'. Or register term rfl (integrator, in the 01 rows). |
| no | `open-09-tree-case-blocks.md` | Request | The Goal Tree should descend into case/next/induction-with blocks (extractor or renderer). Duplicate of open-08-03; 09-05 then restores its :::tree. |
| no | `open-10-01-simp-lesson.md` | §4 | A simp form refused through tactics_deny should say 'not allowed in this exercise', not 'this form … is not available yet'. Same as 10-engine §5.2 and open-03-03. |
| no | `open-10-04-try-workflow.md` | §1 | Treat 'grind => tacticSeq' as a separate registry form, denied until taught, or police the steps inside the script. |
| no | `open-10-04-try-workflow.md` | §2 | tactics_require should count a tactic under all_goals or any_goals when it ran (WTactic.ran). 10-04-ex2m then switches back from names_used. |
| no | `open-10-engine-requests.md` | §1 | Kinds simp-failed, simp-no-progress, max-recursion, grind-failed and try-failed (max-recursion is also asked by 11 and 12). All are verified missing. Restore table in §3. |
| no | `open-10-engine-requests.md` | §2 | expect = 'error unclassified' can never be met (Outcome.lean:132). Let it match an empty kind, or refuse it in the parser. |
| no | `open-10-engine-requests.md` | §5.1, §6.3 | An opt-in simp_args = 'all-used' that fails on linter.unusedSimpArgs (10-01-ex1). |
| no | `open-10-engine-requests.md` | §5.3, §6.2 | tactics_require should count only tactics run on goals that descend from the locked theorem, not a decoy 'have _t : 1 = 1 := by grind'. |
| no | `open-10-engine-requests.md` | §5.4 | Registry predicates for grind modifiers (=, ←, →) and anchor arguments, so that an item can deny them. |
| no | `open-10-engine-requests.md` | §5.5 | The gate-leak scan should cover exercises and solutions. Duplicate of open-05-gate-leak-lint. |
| no | `open-10-engine-requests.md` | §5.6, §6.5 | Tactic Predictor: territory anchors where no candidate closes the goal (none_close, and a failing-demo anchor), in Labs.lean and site labdata. |
| no | `open-10-engine-requests.md` | §5.7 | Echo the info-level 'Try this' under a policy refusal of simp?, try? or exact?. Same as open-11-03-search-output. |
| no | `open-10-engine-requests.md` | §5.8 | ./prove notes should add a '## <item id>' section for each review, AI item and gate paper (or document where those notes go). |
| no | `open-10-engine-requests.md` | §5.9 | Witness after an error. Duplicate of open-03-witness-message. |
| no | `open-10-engine-requests.md` | §6.1 | Compare free-text answers with the whitespace next to operator characters removed. CP2 §14 is related. |
| no | `open-10-engine-requests.md` | §6.4 | closes_all = { thm = "all_goals" }, or tactics_deny_by_name, so that 10-04-ex2m can refuse 'skip' and bullets. |
| no | `open-10-gate-answers-reference.md` | Request | Self-consistency check of the protected ANSWERS and VERDICTS under --reference. Duplicate of open-12-06 §1. |
| no | `open-11-01-fix-the-code-items.md` | §1 | Allow -- @shipped in exercise regions listed in learner_defs, so that a starter can ship a buggy body. Gen.lean still refuses it. |
| no | `open-11-01-fix-the-code-items.md` | §2 | Vacuity guard for learner_defs with a non-Prop result: try a constant and the identity. Asked also by open-11-gate §4a and CP2 §4.3. |
| no | `open-11-01-fix-the-code-items.md` | §3 | Exempt the structural-recursion compiler constants (brecOn, below, casesOn, PProd, PUnit, Unit) from check 11 automatically. The 'match' vocabulary keyword partly covers this; then 01-ex2m drops its seven constants. |
| no | `open-11-03-predictor-environment.md` | Request | Run Tactic Predictor candidates in the environment as it was before the anchored declaration, or document in ARCHITECTURE that search tactics see later declarations. |
| no | `open-11-03-search-output.md` | Round 2 | Information and trace messages (trace_state, also from supplied lines next to a GAP) should reach the check output and the raw log's 'learner messages'. |
| no | `open-11-03-search-output.md` | §1 | Echo 'Try this:' messages in the report, also when the search tactic is denied by the policy. Duplicate of 10-engine §5.7. |
| no | `open-11-04-ex2-helper.md` | Request | cites_helper = { thm = ["helper"] } (must cite a top-level helper declaration), or helpers_checked exempting named helpers from shadowFindings. |
| no | `open-11-06-tactic-set-option.md` | Request (registry) | A registry entry for the tactic form 'set_option <pp.*> <val> in <tactic>', with a predicate that allows only pp.* options. |
| no | `open-11-engine-requests.md` | §1, fixer | Kinds exact-search-failed, max-recursion, simp-max-steps, heartbeat-timeout and max-heartbeats. All are missing. |
| no | `open-11-gate-requests.md` | §2 | The hypotheses check should skip the term walk for a theorem with no hypotheses, and report 'proof term too deep' as a limit, not an engine error. |
| no | `open-11-gate-requests.md` | §4 | Vacuity: (a) a constant variant for data learner_defs; (b) keep the protected bodies of the other learner_defs instead of sorry. |
| no | `open-11-integrator-requests.md` | §2 | Answers under --reference. Duplicate of open-12-06 §1. |
| no | `open-12-01-vacuity-and-answers.md` | §1 | referenceObjects: keep only objects whose type matches the first binder (skip applied families and numerals for non-number binders); report 'no object of the right type'. |
| no | `open-12-04-mutate-output.md` | Request | A generated ./prove mutate transcript (sidecar commands = ["mutate --spec … --impl …"] rendered to generated/out/<key>.mutate.txt). Duplicate of open-12-requests §14. |
| no | `open-12-04-vocabulary.md` | §1 | Drop Dvd.dvd from the logicalCore of check 11 (Vocabulary.lean:33), or add a per-item removal key. |
| no | `open-12-04-vocabulary.md` | §2 | Accept an explicit 'vocabulary = []' and report only a missing key (CheckToml.lean:353 still tests isEmpty). |
| no | `open-12-05-print-axioms-probe.md` | §1 | Plausible-proof probes: keep the information messages of #print axioms, #check and #print as probe output. |
| no | `open-12-05-print-axioms-probe.md` | §2 | The file-level axioms fact should include sorryAx when a declaration uses sorry, or ARCHITECTURE should document that it excludes it. |
| no | `open-12-05-sandbox-status.md` | §1 | Implement Prove.cmdSandbox (--sandbox prints 'not implemented yet'), or make ./prove help say it is a stub. Chapter 12 then restores its 'in force' wording. |
| no | `open-12-gate-requests.md` | §1 | vocabulary_deny (remove logical-core members such as HDiv.hDiv and HMod.hMod per item), or let the guard count a constructs_deny refusal as caught. |
| no | `open-12-requests.md` | §13 | Let an item list extra wrong definitions for the vacuity guard (solutions/<item>/vacuity/extra/<Name>.lean), each reported caught or NOT CAUGHT. |
| no | `open-12-requests.md` | §14 | (a) A mutate transcript (needs an inputs list on MinSecSpec). (b) Make each mutation-arena mutant's before/after match its text (InsertArena S7 mismatch). |
| no | `open-12-requests.md` | §2 | The max-recursion message kind. Duplicate of 10-engine §1 and 11-engine §1. |
| no | `open-12-requests.md` | §3 | The worker names the native_decide axiom differently from lake env lean (ax_1 vs ax_1_1). Find the setting, and decide whether the worker should match the editor. |
| no | `open-12-requests.md` | §4 | Generated outputs for check verdicts (statement lock, axioms, replay, survivors) and for ./prove axioms and mutate transcripts, through demo folders or a commands sidecar. |
| no | `open-12-requests.md` | §7 | Accept version_scoped in check.toml sidecars and copy it into the fact. |
| no | `open-12-requests.md` | §9 | ./prove check <file> and ai-check should print a 'banned construct' policy line for each §7.9 construct (set_option maxHeartbeats 0, native_decide) outside graded regions too. |
| no | `open-CP1-engine-requests.md` | §2 | dev vacuity with either items: probe only theorems that mention the definition, build objects only from data definitions whose type matches, and treat '∀ c, ¬ …' kills as negated. |
| no | `open-CP1-engine-requests.md` | §3 | dev facts should write generated/states for checkpoints/*/states/*.lean (CP2 §5 asks the same). |
| no | `open-CP1-engine-requests.md` | §4 | Exit non-zero, naming the skipped path, when every path named on the command line yields nothing to check. |
| no | `open-CP1-engine-requests.md` | §5 | ./prove goals <file> step list: leave out 'by' nodes and intro binder identifiers; never print '0 goals' for a 'by'. |
| no | `open-CP1-engine-requests.md` | §6 | Report constructs by source syntax (case tags, not Nat.zero/succ), say 'not allowed in your own lines yet' for used-but-unregistered symbols, and make the headline name the failing check. |
| no | `open-CP1-engine-requests.md` | §7 | When Classical.choice comes only from omega on an ∧ goal, name that cause and suggest splitting the goal. |
| no | `open-CP2-requests.md` | §12 | Learner specs: a separate statement vocabulary; decide the learner's spec on the reference implementation over the hidden inputs; a plain decidability message for unbounded ∀. |
| no | `open-CP2-requests.md` | §13 | Verdict evidence: resolve the target relative to the item folder and require the file to exist; optionally a 'shows' field checked against the command's output. |
| no | `open-CP2-requests.md` | §14 | For answers that differ only in spacing, parentheses or case, say 'check the form the task asks for'; and support 'lesson' under --reference. |
| no | `open-CP2-requests.md` | §15 | Witness message when a dependency has an error. Duplicate of open-03-witness-message. |
| no | `open-CP2-requests.md` | §2 | A checkpoint's policy is the path-available set after its 'after' chapter, intersected over the paths that include it. |
| no | `open-CP2-requests.md` | §3 | Mutation: compare mutant meaning modulo auxiliary matcher names, build the challenge mutants after the reference, or let the 'match' vocabulary allow any *.match_<n>. |
| no | `open-CP2-requests.md` | §4.1 | A statement GAP for a definition by equations (a header with no ':=' at the end). |
| no | `open-CP2-requests.md` | §4.2 | The 'if' vocabulary keyword should allow the Decidable instance of the condition whatever its name (Nat.decLt, Nat.decidable_dvd and the like). |
| no | `open-CP2-requests.md` | §4.3, §4.4 | Vacuity for data results and VERDICTS under --reference. Duplicates. |
| no | `open-CP2-requests.md` | §4.5 | An outcome form 'sorry <Name> linter <name>' for a review whose flaw is a linter warning, or the owner accepts the deviation. |
| no | `open-CP2-requests.md` | §5 | dev facts over checkpoints/*/states/*/attempt/*.lean. Duplicate of CP1 §3. |
| no | `open-capstone-essentials-engine.md` | §2 | Map a file inside a capstone part folder to its part for ./prove check <file>. |
| no | `open-capstone-essentials-engine.md` | §3 | VERDICTS and ANSWERS under --reference. Duplicate of open-12-06 §1. |
| no | `open-capstone-essentials-engine.md` | §4 | Wording: '(1 package)' or '(1 entry)' instead of '(1 pull requests)'; an optional per-table hint instead of 'look at the proof state again'. |
| no | `open-capstone-essentials-engine.md` | §5 | Implement ./prove ai-check --against (still notImplementedIO). The capstone then adds 'ai-check' to the protected evidence. |
| no | `open-capstone-essentials-engine.md` | §7 | ./prove hint should accept the capstone part IDs, read capstones/<name>/HINTS.md, and record levels for 'passed with help'. |
| no | `open-capstone-essentials-engine.md` | §8 | Policy: treat 'induction e' or 'cases e' on a non-variable e as the generalize entry (40-03). Then add sums mutant M7. |
| no | `open-site-front-door-and-labs.md` | §5 (registry wording) | Registry text for 'exists': its territory sentence uses a word the banned-word lint flags as a judgement (§2.8), which is a build warning. Reword it, for example '∃ goals whose remainder a tactic can close'. |

## site (68)

| Blocking | File | Section | Request |
|---|---|---|---|
| yes | `open-00-requests.md` | §2 | A collapsible spoken-reading and input card, generated from UNICODE, in the sticky strip of every lesson from 00-03 on. It does not exist yet. |
| yes | `open-00-requests.md` | §3 | Generate figures I38 (course map) and I39 (spine and branches) in figgen from course.json and paths.json. Nothing renders them yet. 00-05 and 12-06 then place the directives. |
| yes | `open-00-requests.md` | §4 | The editor workbench card from one source, shown on the reference page and embedded in 00-05. |
| yes | `open-01-02-construct-count.md` | Cause 2 | Count the six-construct cap from the registry 'counts' field, not isLibraryConstant's dot regex (still in lint.mjs:51). This is the canonical request; 01-schedule-round2 §2, 02-02, 02-06 and 07-02 ask the same. 01-02 now reports 'found 14'. |
| yes | `open-01-04-front-matter-constructs.md` | Request | The parser must accept a quoted item that contains braces ('{α}'); the site refuses braces even inside quotes. The engine reader already accepts quoted '@f' and '{α}'. Or the integrator respells the token (for example 'implicit binder'). Same as open-02-01. |
| yes | `open-01-construct-schedule-round2.md` | 2 | Count by the registry 'counts' field (Nat, Int, Bool, String, true, false, \and, \to). Duplicate of open-01-02 cause 2. |
| yes | `open-01-site-recall.md` | Request | RECALL keeps the front-matter cards when no card is due. Any fallback counts back along the viewer's path and skips lane lessons. Today the global-order fallback leaks 01-00-a, which gives away the answer to 01-02 commit a (initRecall unchanged). |
| yes | `open-02-01-front-matter-constructs.md` | Request (site) | Canonical parser fix: parseFrontMatter in site/lib/md.mjs accepts double-quoted flow items that contain , [ ] { } and compares the unquoted text with chapter.json (line 86 still splits on every comma). Fixes 01-03, 01-04, 02-01, 02-02, 02-05, 03-02, 06-04, 09-06, 10-01 and 10-03. |
| yes | `open-02-02-front-matter-constructs.md` | Request | Cannot write [a, b] in front matter. Duplicate of the open-02-01 parser fix; restore [a, b] as the fourth item afterwards. |
| yes | `open-02-integrator-requests.md` | §2 | Front-matter spelling of three tokens. Duplicate of the open-02-01 parser fix. |
| yes | `open-03-02-front-matter-constructs.md` | Request | ⟨hp, hq⟩ splits at its comma. Duplicate of the open-02-01 parser fix (site and engine); the registry name is engine-owned if it is respelled instead. |
| yes | `open-06-integrator-requests.md` | C | 06-04 '⟨w, h⟩' front matter. Duplicate of the open-02-01 parser fix (the build reports the 06-04 mismatch). |
| yes | `open-09-06-front-matter-constructs.md` | §1 (parser) | #[…], a[i]? and a[i]! cannot be written in front matter. Duplicate of the open-02-01 parser fix, or the integrator respells them. Afterwards restore the three tokens after Array. |
| yes | `open-09-integrator-requests.md` | §2 | The 09-06 constructs lint error. Duplicate of the parser fix (or a respelling); one answer for chapters 02 and 09. |
| yes | `open-12-06-requests.md` | §3 | Exempt items whose solution mirror holds a VERDICTS.toml and no .lean from the Essentials browser-version rule (§10.6), or define their browser version. The build warns on 12-06-ex1, ex2 and ex2m. |
| no | `open-00-proof-theater-failed-decl.md` | Request 1 | Proof Theater: under the focused state, add a strip with the theorem's open and failed goal counts. |
| no | `open-00-proof-theater-failed-decl.md` | Request 2 | Never print 'no goals left' for a declaration that has a failed step. Same request as open-11-theater-after-error §1 and open-11-engine-requests §2. proof-theater.js marks the failed step but still shows later frames as closed. |
| no | `open-00-proof-theater-failed-decl.md` | Request 3 | Predict mode: say whether the count asked for is the focused case or the whole theorem, and score it that way. Chapter 00 then drops two workaround sentences from the 00-02 LAB. |
| no | `open-00-requests.md` | §1 | Proof Theater: an optional plain-English gloss per anchor (labs/models/proof-theater/<key>.json). Refuse a gloss for an unknown anchor or one that contains ⊢. |
| no | `open-00-requests.md` | §10 (callout after reveal) | Render a misconception callout only once the reveal it follows is open. Same request as open-04-site-requests §4. |
| no | `open-00-requests.md` | §10 (per-placement truth) | An optional per-placement 'truth' in site/misconceptions/M<n>.json, shown by the callout on that lesson. Chapter 00 then drops its glossing sentences for M8 and M1. |
| no | `open-00-requests.md` | §11 | Give '·' the reading 'focus on the next goal' only inside code, never between digits in prose. Related to open-03-dot-gloss. Still global in lean-highlight.mjs. |
| no | `open-00-requests.md` | §19 | Number commits: per-value bands (band: =3 …) matched before the percentage bands. Let 'other' carry no tag, and allow 'close' to be left out when 10% of the answer is below 1. |
| no | `open-00-requests.md` | §20 | Print 'Time: X on every lens' when all lens times are equal. Leave out an empty chapter-level HINTS block. |
| no | `open-00-requests.md` | §21 | Strip the SPDX, copyright and '-- @' header lines from the Proof Theater source pane. |
| no | `open-00-requests.md` | §22 | Resolve {{lesson NN-LL}} for a planned lesson that is not built yet to a non-link span or its future URL. The build still fails with 'unknown lesson'. |
| no | `open-00-requests.md` | §27 | Show commit b only after commit a is answered (collapsed until then; without JS, show both). |
| no | `open-00-requests.md` | §30 | Goal Tree cards at phone width: wrap long goal lines, or let each card scroll. |
| no | `open-01-construct-schedule-round2.md` | 3 (message) | The constructs-mismatch lint should print the list difference, not two lists that read alike. |
| no | `open-01-integrator-requests.md` | New (site) | Backticks in lesson titles render literally (01-01). Duplicate of open-09-title-backticks. |
| no | `open-01-number-commit-close.md` | Request | A number commit can declare an exact answer; then course.js counts 'close' as wrong and the lint stops requiring a close band. course.js:240 still counts close as right. |
| no | `open-02-05-front-matter-and-figures.md` | §2 | Allow a body-less :::figure inside :::deeper and :::preview (md.mjs still says 'directives never nest'). Chapter 02 then moves I18 into the universes fold. |
| no | `open-02-06-do-requests.md` | §4 | Read '←' as 'from' in general; add '(rewrite right to left)' only inside rw/rewrite/simp only brackets. lean-highlight.mjs is unchanged. |
| no | `open-02-06-do-requests.md` | §5 | Render code spans in lesson titles. Duplicate of open-09-title-backticks. |
| no | `open-02-generated-instance-tree.md` | Request (site) | A :::tree-like renderer for that data in the I34 grammar, so 02-05 can place it beside the concept figure. |
| no | `open-02-integrator-requests.md` | §4 | Figure inside :::deeper. Duplicate of open-02-05 §2. |
| no | `open-02-requests.md` | §11 | Per-lane recall substitutes (recall: [02-01-a\|02-00-b, …]), showing the reader's lane card. |
| no | `open-02-review-label.md` | Request | 'Beyond the lessons' review label: say 'Review a teammate's change', or read the first heading of REVIEW.md. build.mjs:999 still hard-codes 'proof'. |
| no | `open-02-site-tables.md` | 1 | Pipe tables whose cells are code spans scroll in their own box at phone width instead of wrapping the code. |
| no | `open-02-site-tables.md` | 2 | Render a table cell that holds only a {{fact … eval}} in the code font, or offer a {{fact … eval code}} form. |
| no | `open-03-dot-gloss.md` | Request | Context-dependent gloss for '·': inside parentheses it is 'the argument of this small function'; at the start of a tactic line it is the focus bullet. Related to open-00 §11. |
| no | `open-04-annotated-state.md` | Request | An optional labels= list on :::state, rendered as callouts beside the matching lines. |
| no | `open-04-output-wrapper.md` | Request | A {{output <key> lean}} variant that shows only Lean's messages, or a visual split between the checker's header and verdict and Lean's lines. |
| no | `open-04-site-requests.md` | §1 | SAFE and CHOICE badge titles that match the course definition, not 'reversible' and 'creative'. |
| no | `open-04-site-requests.md` | §2 | Label a dead :::tree leaf '✗ dead end' (or with its goal), without the placeholder tactic text 'sorry'. |
| no | `open-04-site-requests.md` | §3 | Proof Theater Infoview: wrap long context lines at narrow widths with a hanging indent. |
| no | `open-04-site-requests.md` | §4 | Hide a misconception callout until its commit is answered, or lint callouts placed between COMMIT and REASON. Duplicate of open-00 §10. |
| no | `open-04-site-requests.md` | §5 | Make U+2223 ∣ distinguishable from \| in .fig-goal and .iv-text (glyph treatment or tint). |
| no | `open-04-site-requests.md` | §6 | Tactic Predictor outcome table at 390 px: stack it as one card per row. |
| no | `open-06-integrator-requests.md` | Item 8 | Quantifier Game: a 'feedback' field shown only after the learner's verdict, so explanations can return there. |
| no | `open-07-site-requests.md` | §1 | Draw a failing step as a dead-end leaf ('fails here') in :::tree. Let dead= and tree keys name a declaration (key#decl@anchor), because the examples' declarations merge. |
| no | `open-07-site-requests.md` | §2 | Code spans in titles. Duplicate of open-09-title-backticks; then 07 restores its backticked titles. |
| no | `open-08-03-goal-tree-case.md` | Request (site) | Or in figgen 'grow': attach steps inside case/next/with blocks under the block's goal. |
| no | `open-09-06-front-matter-constructs.md` | §2 | Canonical: let .goal-inline wrap (figures.css:67 is still white-space: nowrap) or cap it with its own scroll. open-10-integrator §7 asks the same. |
| no | `open-09-title-backticks.md` | Request | Canonical: render inline code in lesson titles (<code> in the H1, lists and navigation; plain text in <title>). Backticks are verified literal in the built 09-05 h1 and title. Asked also by 01, 02-06 §5, 07 §2 and 11 §3. |
| no | `open-10-02-deciders.md` | §5 | Optional: exempt 'revisit' misconception callouts from the 'not tested by a commit' warning (M3 in 10-02). |
| no | `open-10-integrator-requests.md` | §7 | .goal-inline wrap. Duplicate of open-09-06 §2. |
| no | `open-11-engine-requests.md` | §2 | Proof Theater on several failed declarations. Duplicate of open-00-proof-theater-failed-decl; also start each declaration's frames with its name. |
| no | `open-11-integrator-requests.md` | §3 | Titles with backticks. Duplicate of open-09-title-backticks. |
| no | `open-11-integrator-requests.md` | §5 card message | Let cards quote a generated message: a first_error_text fact field (engine) or {{output}} in card q/a, so that 11-01-b can show the real omega line. |
| no | `open-11-theater-after-error.md` | 1 | After a failed step, grey out the later frames of that declaration, labelled 'not run: the step above failed'. |
| no | `open-11-theater-after-error.md` | 2 | Proof Theater source pane collapsible, and closed by default under about 600 px. |
| no | `open-12-06-requests.md` | §2 | I39 rendering. Duplicate of open-00 §3; 12-06 then adds its I39 directive. |
| no | `open-12-requests.md` | §11 | Mutation Arena at phone width: show only the changed line of a systematic mutant, collapse the source panel, and put the tick list beside the selector. |
| no | `open-12-requests.md` | §5 | I39. Duplicate of open-00 §3. |
| no | `open-CP1-integrator-requests.md` | §1 | A checkpoint page per CP (/learn/prove-it/checkpoints/CPn/) rendering the README and parts, without answer keys, and with a generated time (no such pages are built). |
| no | `open-CP2-requests.md` | §8 | Checkpoint page for CP2. Duplicate of CP1-integrator §1. |
| no | `open-capstone-essentials-integrator.md` | §3 | A capstone page (README, BRIEF and RUBRIC, with part links and hint reveals); mark the Essentials path's final capstone step 'grader not available yet'; include the documents time (D3) in path totals. |

## integrator (93)

**Resolved 2026-12-01 by the integrator.** Each source file now ends with an "Integrator resolution" section and its status line says so; the rows below are kept as the triage recorded them.

| Blocking | File | Section | Request |
|---|---|---|---|
| yes | `open-01-03-front-matter-constructs.md` | Request | Preferred fix: drop f(x, y) (misconception M86, not syntax) from the 01-03 schedule row and chapter.json. That clears both 01-03 build errors. The alternative is the quote-aware parser of open-02-01. |
| yes | `open-01-construct-rows.md` | Integrator half | Add schedule rows for the registered entries +, *, -x, %, <, ≤, >, ≥, "…", true, false, &&, \|\|, !, != and ++ (01-01/01-02), and =, == and term rfl (01-05), each also at 01-00, with chapter.json in one change; then run dev constructs. dev constructs --check still lists 35 tokens waiting. |
| yes | `open-01-construct-schedule-round2.md` | 1 | Promote the chapter.json proposals into generated/schedule.constructs.json: a new 01-00 row, the operator items at 01-01 and 01-02, and the 01-06 drop. split-check still reports 01-00, 01-01, 01-02 and 01-06. |
| yes | `open-01-construct-schedule-round2.md` | 3 (keys) | 01-03 key collisions: f(x, y) splits at its comma, and the cdot-fun and cdot-dot registry keys share one token '(· + 1)'. Respell in registry, schedule and chapter.json together, or rely on the quote-aware parser. |
| yes | `open-01-construct-schedule-round2.md` | 6 | Bring 01-02 to six counted constructs. Options: (a) one registry entry for the comparison family; (b) move <, ≤, ≥ to 01-03; (c) count -x together with Int. The chapter applies the choice. |
| yes | `open-01-integrator-requests.md` | §7 | A constructs row for 01-00 (the union of the 01-01 to 01-05 rows plus the operator rows), and the same list in chapter.json. It overlaps round2 §1; the cap exemption is round2 §5. |
| yes | `open-02-02-front-matter-constructs.md` | Second finding | Drop ':::deeper' (and mutual, which is deeper-only) from the 02-02 schedule row. Count Option and List as constants (see open-01-02 cause 2). |
| yes | `open-02-05-front-matter-and-figures.md` | §1 | 02-05 tokens 'deriving Repr, BEq, DecidableEq, Hashable' and '[C α]' cannot be written. Respell them (for example 'deriving'; the lesson now shows only Repr and BEq) or wait for the parser fix. Restore the line afterwards. |
| yes | `open-02-integrator-requests.md` | §1 | Register the 61 chapter 02 rows. Duplicate of open-02-registry. On the real tree only 4 of the 22 references pass. |
| yes | `open-02-registry.md` | Chapter 09 | Chapter 09 references also wait on these rows (09-04-ex2, 09-ai1, both gates). Duplicate. |
| yes | `open-02-registry.md` | Integrator rows | Schedule rows for the registered chapter 02 tokens: α × β, (a, b), .c, none, some, List.nil/cons, Nat.zero/succ, List.length/map, pure, Except.ok/error, get, set, modify, throw and { s with … }, at the 02-0x lessons and 02-00. Also resolve the '== at 01-05' conflict. |
| yes | `open-03-integrator-requests.md` | §1 (rows) | Schedule rows: term rfl at 01-05/01-00; trivial and True.intro at 03-02 (engine entries missing); Decidable and Decidable.decide at 03-01; + and *; nested 'by' (see §8). Until then chapter 03 states a 'write by rfl' course rule that contradicts its thesis. |
| yes | `open-06-integrator-requests.md` | A (schedule) | Schedule rows: Nat.lt_add_one, Nat.zero_le, Nat.le_refl and Nat.le_trans (06-01); Nat.lt_irrefl, Nat.not_lt_zero and Exists.intro (06-03); Nat.lt_trans, List.max?, List.max?_eq_none_iff, List.max?_eq_some_iff and Option.eq_none_or_eq_some (06-05). The build has 20 'unknown constant {{name}}' errors in 06. |
| yes | `open-06-integrator-requests.md` | B | Operator rows +, <, ≤, >, ≥, *, % at 01-02 and 01-00, so that every path through 06 has them. Duplicate of open-01-construct-rows. |
| yes | `open-07-integrator-requests.md` | §1, §2 | +, *, ≤, < and term rfl rows (for a blank calc in 07-05 Stretch, and ⟨0, rfl⟩). Duplicate of open-01-construct-rows. |
| yes | `open-07-integrator-requests.md` | §3 (schedule) | Schedule rows: Nat.add (07-01); Nat.add_assoc, mul_comm, mul_assoc, mul_one, one_mul, mul_zero, zero_mul, mul_add, two_mul and Eq.subst (07-02); move ▸ to 07-03; List.map (07-04); Nat.add_mul, List.append_nil, append_assoc, length_append and List.length (07-05). Drop Nat.succ_eq_add_one, _left, _right and succ from 07-02. 14 of 25 references fail. |
| yes | `open-08-gate-builder.md` | §1, §2 | The gate, twin, review, mx and ai1 references wait on the Nat.zero/succ, List.nil/cons, + and < rows. Duplicate of open-08-integrator §9. |
| yes | `open-08-integrator-requests.md` | §1, §7, §9a | Land the rows with introducedBy at both the full-path lesson and the fast lane: Nat.zero, Nat.succ, List.nil and List.cons at 02-02 and 02-00; +, *, ≤, < and term rfl at 01-0x and 01-00. 14 of 30 items are refused. |
| yes | `open-08-integrator-requests.md` | §2 | Schedule rows Nat.mul_add, Nat.add_mul and Nat.mul_comm (08-02) and Nat.strongRecOn (08-05), with chapter.json; engine entries are also needed (Nat.strongRecOn and Nat.mul_comm are absent from the registry). |
| yes | `open-09-integrator-requests.md` | §1 | 13 chapter 09 references wait on the open-09-registry and open-02 rows. Duplicate. |
| yes | `open-09-registry.md` | §1 (tactic row) | After a 'yes', add {lesson: 09-03} to split's introducedBy in generated/schedule.tactics.json. split-check already reports '09-03: split is in introduces but not in schedule.tactics.json'. |
| yes | `open-09-registry.md` | §2 (schedule) | Rows: Nat.gcd, gcd_dvd_left/right, dvd_gcd, dvd_zero and dvd_mod_iff (09-01); List.mem_cons (09-02); Nat.mod_lt (09-03); the IO, Array and String constants (09-06); and a core ∈ term row (mem-term) at 06-01. |
| yes | `open-10-05-automation-hides-the-idea.md` | §1 | Rows for 10-05-ex2, ex2m and ex3: Nat.mul_add, Nat.add_mul, List.length_cons, List.Perm.cons/trans/swap/refl, the constructors and ≤. Duplicate of open-10-integrator §1, §2 and §9. |
| yes | `open-10-gate-builder.md` | §1 | The gate, twin, review and mx references wait on the constructor, Nat.mul_add/add_mul and < rows. Duplicate. |
| yes | `open-10-integrator-requests.md` | §1 (schedule) | Rows: List.length_cons, List.length_nil, List.length_singleton, Nat.gcd, Nat.gcd_zero_left/right, Nat.gcd_mul_right_right and Nat.dvd_mul_right (10-01); DecidableEq, DecidablePred and Nat.decEq (10-02); List.Perm.refl/cons/trans/swap (10-05). |
| yes | `open-10-integrator-requests.md` | §2, §6, §9 | Constructor rows at 02-02 and 02-00, and ≤, < and + at 01-0x and 01-00. Duplicate of open-08 §9; Gate 10 Part B has no legal route until Nat.mul_add/add_mul land. |
| yes | `open-11-construct-rows.md` | Rows (schedule) | +, *, %, <, ≤, α × β and rfl at 01-02 and 01-00; Nat.zero/succ and List.nil/cons; ite_eq_left/right at 11-01; plus the 11-01, 11-03 and 11-05 constant table. 15 items are refused today. |
| yes | `open-11-gate-requests.md` | §1 | The gate, twin, review, mx and ai1 references wait on the rows. Duplicate of open-11-construct-rows. |
| yes | `open-11-integrator-requests.md` | §1 | Rows for the 15 refused items. Duplicate of open-11-construct-rows. |
| yes | `open-12-gate-requests.md` | §4 | ≤, % and + rows for 12-gate, the twin, review, ai2 and ai3. Duplicate of open-12-requests §1. |
| yes | `open-12-requests.md` | §1 | The 01 operator, true/false and rfl rows, plus List.length (02-02), List.count (12-01, engine entry absent), some/none (02-02) and List.nil/cons (08-01). |
| yes | `open-12-requests.md` | §8 | A core row for ∈ on lists («term_∈_», read 'is a member of') at 06-01 or 12-01; the engine entry is absent. Blocks 12-01-ex2. |
| yes | `open-CP1-integrator-requests.md` | §6 | Do not list CP1 as available on the path pages until engine §1 lands. Then remove the 'Not gradable yet' and 'How to check today' notices and walk the checkpoint. |
| yes | `open-CP2-requests.md` | §9 | <, ≤, +, List.nil/cons, Nat.zero/succ and core ∈ rows. Duplicate; every CP2 reference passes with them simulated. |
| yes | `open-capstone-essentials-integrator.md` | §1 | The rows of open-08 §9, open-10 §1 and the chapter 07 proposals at 07-02 (List.Perm.*, constructors, + * ≤ <, Nat.mul_add/add_mul/mul_one/one_mul). Duplicate. |
| no | `open-00-requests.md` | §12 | Once §10 lands, add M2's 00-01 per-placement truth ('a proof covers every input its statement allows'). |
| no | `open-00-requests.md` | §17 | Append I169, I41b and I170 to the chapter 00 'Figures:' line of CURRICULUM.md. Verified absent. |
| no | `open-00-requests.md` | §18 | START.md: write the full palette name 'Lean 4: Server: Restart File'. It still says 'Lean 4: Restart File'. |
| no | `open-00-requests.md` | §24 | Move register row I41 to chapter 01 (first placement 01-01), drop its 00-03 placement and front-matter entry, and name I41b in the CURRICULUM chapter 00 line. |
| no | `open-00-requests.md` | §26 | Register propext, Quot.sound and Classical.choice: introduced in 41-05, mentioned read-only in 00-04 and 05-06. Needs engine registry entries and schedule rows. None is registered. |
| no | `open-00-requests.md` | §28 | Put 09-01 on Essentials, or name the Essentials lesson where split arrives. Depends on the split ruling in open-09-registry. |
| no | `open-00-requests.md` | §7 (row) | Schedule the registered unary minus (-x, «term-_») at 01-02 and 01-00, as part of the open-01-construct-rows rows. The 00-02 and 00-03 READMEs then name the lesson. |
| no | `open-01-06-construct-count.md` | §1 | Drop ':::deeper' and 'export' from the 01-06 schedule row. The chapter already dropped them, and split-check reports 01-06 disagreeing with the schedule. |
| no | `open-01-integrator-requests.md` | §8 | Register Nat.add, Nat.succ, Nat.gcd and Nat.gcd_comm at 01-06 as names to read, and give Nat.add_comm a 01-06 mention row. Needs engine entries for the four; none is registered. |
| no | `open-02-01-front-matter-constructs.md` | Alternative | Or respell the tokens without braces or commas ('structure instance' and similar) in the schedule, chapter.json and the registry rows together. |
| no | `open-02-06-do-requests.md` | §2 | 02-06 row: drop the duplicate 'do' and 'Option', and count Except and StateM as constants or move StateT to deeper-only. The build still says 'found 10'. |
| no | `open-02-integrator-requests.md` | §3 | Schedule count fixes: 02-01 (merge .1/.2 or move open to 01-06); 02-02 (drop :::deeper and mutual); 02-06 (drop the duplicate do, merge let into do, move Id.run, StateT and >>= out of the count); 02-03 (drop ∘ and \|>). |
| no | `open-02-requests.md` | §4 | In the CURRICULUM chapter 02 'Figures:' line, add '(I21 and I44 also in 02-00)'. |
| no | `open-02-requests.md` | §5 | Optional: add 02-00 'revisit' placements to M57.json, M91.json and M39.json (absent). |
| no | `open-03-integrator-requests.md` | §8 | Move the nested-'by' row from 04-05 to 03-02 in the schedule and chapter.json; 03-02 then lists it in its front matter. |
| no | `open-03-notes-gitignore.md` | Request | Add chapters/*/NOTES.md and math/chapters/*/NOTES.md to .gitignore (only NOTES.md.bak* is there). Then chapter 03 drops four warning sentences. |
| no | `open-03-plus-construct.md` | Request | Rows for «term_+_» and «term_*_» at 01-01. Duplicate of open-01-construct-rows. |
| no | `open-04-integrator-requests.md` | §1 | Nat.dvd_add at 04-03 (schedule row and chapter.json); not in the registry, so it also needs an engine entry. Chapter 04 then moves the supplied 'apply Nat.dvd_add' lines into the GAPs. |
| no | `open-05-engine-requests.md` | §5.1, §6.4 | A .github workflow step (CI owner) that runs scripts/ci/truth-table-check.sh; only check-all.sh runs it. Chapter 05 may then delete demos/TruthTableVerdicts.lean. |
| no | `open-05-glyph-font.md` | Integrator | Add Prove It Mono (a JuliaMono 0.63.2 subset, SIL OFL 1.1, site/assets/fonts/) to NOTICE.md. Verified absent; open-site-front-door §5 asks the same. |
| no | `open-05-integrator-requests.md` | §1 Or.elim/And.left | Optional rows for Or.elim, And.left, And.right, And.symm and id, which check 12 now refuses. |
| no | `open-05-integrator-requests.md` | §1 nomatch | Keep nomatch term-only, or register the tactic form 'nomatch h' at 05-03. |
| no | `open-05-integrator-requests.md` | §2 | Optional: add an 05-04 'revisit' placement to M25.json and to 05-04's chapter.json (absent). |
| no | `open-05-integrator-requests.md` | §3 | Confirm the local_tags shape {tag, lesson, belief, truth}. The site already renders it. |
| no | `open-05-integrator-requests.md` | §6.2 | Rows (and engine entries) for Int.lt_trichotomy, Nat.dvd_add, ≠/Ne (05-03), Classical.propDecidable (05-06) and the Nat.instDvd card (05-01). |
| no | `open-05-integrator-requests.md` | §6.3 | Decide which lesson owns Nat.dvd_trans (scheduled at 03-04, taught at 04-04 in CURRICULUM) and align the schedule with CURRICULUM. |
| no | `open-05-readme-times.md` | generated/times.json | Commit generated/times.json from 'node site/build.mjs --times'; it does not exist yet. |
| no | `open-06-integrator-requests.md` | Item 3 | Respell the binder keys '∀ n ≥ N,', '∀ x ∈ xs,' and '∃ x > 0,' without the trailing comma in the schedule and registry names. |
| no | `open-06-integrator-requests.md` | Item 5 | Remove #check from the 06-06 schedule row (split-check reports 06-06), and move Exists.intro to 06-03. |
| no | `open-06-integrator-requests.md` | Item 6b | A 'Type' construct row at 01-02, so that a header with (User : Type) inside a region is safe. |
| no | `open-06-integrator-requests.md` | Item 7 | split-check: drop the 06-01 placement from row I9 (chapter 03 figures.json). 06 uses I9b instead. |
| no | `open-07-integrator-requests.md` | §5 | Confirm that Essentials lessons 08 to 12 need no rw … at, rwa or funext (chapter 08 confirmed it for itself), or schedule them on Essentials. |
| no | `open-08-integrator-requests.md` | §3 | Align the CURRICULUM chapter 08 exercises sentence (two Stretches) with AUTHORING §7.10 (one Stretch). |
| no | `open-08-integrator-requests.md` | §8 | Remove the placement {lesson: 08-01} from row I9 in chapter 03 figures.json; split-check still reports it. |
| no | `open-09-06-front-matter-constructs.md` | §1 (count) | Make lake new, lake build and lake exe reading-only rows (counts: false) in the schedule and registry, so that 09-06 counts five. |
| no | `open-09-integrator-requests.md` | §3 | 09-06 counts eight constructs: make the lake rows reading-only. Duplicate of open-09-06 §1 (count). |
| no | `open-09-integrator-requests.md` | §4 | Add {lesson: 09-06, note: preview} to site/misconceptions/M1.json (absent). The chapter then adds a callout. |
| no | `open-10-01-simp-lesson.md` | §1 | The chapter uses attr-simp; respell the schedule item @[simp] as attr-simp (split-check reports 10-01). Duplicate of open-10-integrator §8. |
| no | `open-10-03-grind-lesson.md` | §1 | The chapter applied attr-grind; respell the schedule item @[grind] as attr-grind. Duplicate of open-10-integrator §8. |
| no | `open-10-04-try-workflow.md` | §3 | List.length_append (07-05) and Nat.gcd (10-01) rows. Duplicate. |
| no | `open-10-gate-builder.md` | §3.3 | CI should elaborate protected evidence files such as solutions/…/gate/residue/ResiduePin.lean, or say where such evidence belongs. |
| no | `open-10-integrator-requests.md` | §8 | Respell the schedule items @[simp] and @[grind] as attr-simp and attr-grind; mirror I66 (form F) and I66b in the global register if it keeps a copy. |
| no | `open-11-04-constructs.md` | 1 | +, * and ≤ rows for 11-04-ex1, ex2 and ex2m. Duplicate. |
| no | `open-11-04-constructs.md` | 2 | Nat.mul_dvd_mul in the 11-04 row (engine entry absent), so that the warm-up passes without search = true. |
| no | `open-11-06-tactic-set-option.md` | Request (schedule) | A schedule row at 11-06 on every core path for that tactic form. 11-ai1 must deny it first. |
| no | `open-11-integrator-requests.md` | §4 | Optional: add revisit placements (M44 at 11-06) to the misconception files and chapter.json. |
| no | `open-11-integrator-requests.md` | §5 cheats | A CI step (CI owner) that copies each solutions/…/gate/cheats/C<k> file over a scratch starter and asserts 'goal not met'. |
| no | `open-12-05-sandbox-status.md` | §2 | CI owner: add the lake comparator job for chapter 12 items, or record its date in AUTHORING §11 (no workflow has it). |
| no | `open-12-requests.md` | §10 | Add .github/CODEOWNERS with the §13.7 protected paths and require code-owner review (absent; .github has only workflows/). |
| no | `open-12-requests.md` | §12 | Correct CURRICULUM 23-03 '[V] standard axioms only' for bv_decide (it carries a native axiom); chapter 23 pins it in a demo. |
| no | `open-CP1-integrator-requests.md` | §2 | +, *, < and ≤ rows. Duplicate. Afterwards the CP1 texts listed in its table change. |
| no | `open-CP1-integrator-requests.md` | §8 | A repository lint: a check.toml comment under checkpoints/ may not name an either-pair theorem together with true, false, statement or negation, and may not quote tactic text. |
| no | `open-CP2-requests.md` | §10 | Pick one shape for CP1 and CP2: self-checked or graded states tasks, and 'covers' as chapters or as lessons. Record it in BUILDER-NOTES. |
| no | `open-CP2-requests.md` | §7 | CI owner: add checkpoints/*/review/, checkpoints/**/audit/ and chapters/*/gate/**/audit/ to UNTRUSTED in scripts/ci/lib.mjs and to root AGENTS.md. |
| no | `open-capstone-essentials-integrator.md` | §2 (fixture lint) | The AI-fixture lint of AUTHORING §13.6 (banner, no URL, shell command or IO) is not implemented in scripts/ci. |
| no | `open-site-front-door-and-labs.md` | §2 (workflow) | CI owner: run 'node site/tools/evaluation-stepper-lean.mjs --run' wherever truth-table-check.sh runs. |
| no | `open-site-front-door-and-labs.md` | §3 | Check site.json paths_info and personas against CURRICULUM.md whenever a branch changes. |
| no | `open-site-front-door-and-labs.md` | §5 NOTICE | JuliaMono entry in NOTICE.md. Duplicate of open-05-glyph-font. |

## chapter (44)

| Blocking | Chapter | File | Section | Request |
|---|---|---|---|---|
| yes | 06 | `open-06-integrator-requests.md` | Item 9 | After the rows land, run the confirmation on the real repository: all 25 references, the review, ai1, the gate and twin with their M1-M7 mutants, dev facts --check, dev gen --check and a build with no 06 errors. |
| yes | 08 | `open-08-integrator-requests.md` | §9 (after rows) | After the rows land: add the constants to the 08-02 and 08-05 constructs with {{name}}, rerun every --reference and both gates, and rerun the M1-M6 mutants of both gates on a scratch copy. |
| yes | 10 | `open-10-integrator-requests.md` | §9 rerun | After the rows land, rerun the 10-05 references, mx, review, both gates and the M1-M8 mutants on a scratch copy of the real repository; record in AUDIT-LOG/10. |
| yes | 11 | `open-11-construct-rows.md` | Restore | After the rows land: rerun the chapter --reference until 0 not met, remove the search = true workarounds (01-ex1, 01-ex2, 02-ex2, review), write {{name}}, and append 'Chapter applied'. |
| no | 00 | `open-00-requests.md` | §14 (follow-up) | The engine fix landed. Delete the 'headings meant for lessons that prove a theorem' sentence, still present in 00-05 EXPLAIN IT. |
| no | 00 | `open-00-requests.md` | §15 (follow-up) | my-proofs init now works. Restore the present tense in 00-05 and CONCEPTS.md (line 193 still says 'from 01-05 … will add'), per the AUDIT-LOG restore table. |
| no | 01 | `open-01-03-front-matter-constructs.md` | Restore | After the row changes, copy the new row into the 01-03 front matter, rerun build, dev gen --check and split-check, and record the result in AUDIT-LOG/01. |
| no | 01 | `open-01-04-front-matter-constructs.md` | Restore | After the fix, put '{α}' back as the first item of the 01-04 constructs. |
| no | 01 | `open-01-construct-rows.md` | Round 2 restore | Once the rows land, undo the temporary swaps in 01-03-ex2 (atMost helper) and 01-03-ex2m (mul/next helpers, constructs_deny app), rerun --reference, and strike the AUDIT-LOG restore rows. |
| no | 02 | `open-02-01-front-matter-constructs.md` | Restore | Put '{ x := … }' back as the second construct of 02-01. |
| no | 02 | `open-02-integrator-requests.md` | §5 | The stepper format is resolved. Commit labs/models/evaluation-stepper/02-…/ListLength.json and switch 02-03 and 02-00 from 'lab: none' (still none) to :::lab evaluation-stepper. |
| no | 02 | `open-02-registry.md` | Restore table | After the rows land, turn the code-span constants into {{name}}, rerun all 22 references on the real tree, and record the results. |
| no | 03 | `open-03-01-eq-beq-reading.md` | Request | 01-05 already reads == as 'test-equals' (line 101), and I41 has no == row. 03-01 line 195 still says 'In lesson 01-05 you read == as equals', which is now false; drop it. |
| no | 03 | `open-03-integrator-requests.md` | §1 (restore) | Once the rows land, remove the course-rule notes listed in §1 restore steps 1 to 4 (02 And fold, 03-ex2 README, three HINTS, both gate READMEs), then rerun check and build. |
| no | 03 | `open-03-integrator-requests.md` | §7 | Add math/chapters/03-…/live/RealEqualityIsAProp.lean, elaborate it in the Mathlib package, and pin decide's behaviour. Then add the 03-01 :::from-math live link. Needs the math package built. |
| no | 04 | `open-04-integrator-requests.md` | §8 | math/chapters/04-…/live/RealAddPos.lean (apply add_pos) in the Mathlib package, then the 04-03 :::from-math live link. |
| no | 04 | `open-04-recall-03.md` | Request | Chapter 03 is built and the recall warnings are gone. Check cards 03-01-b to 03-04-b against chapter 04's RECALL descriptions and reword where they differ. |
| no | 05 | `open-02-integrator-requests.md` | §6 | I21, I9, I7 and I149 SVGs all exist now. Place them in 05-01 to 05-06 per open-05-integrator-requests §4/§6.1; the build still warns that 05 front matter differs from the register placements. |
| no | 05 | `open-03-integrator-requests.md` | §3 | 05-06 caption for I149 must not say 'now active' (I149 now has eight cards, counterexample dashed). Part of the 05 figure placement. |
| no | 05 | `open-04-integrator-requests.md` | Round 2 (05 notes) | 05-02: state that constructor on ∨ is a CHOICE and pin Lean's warning in a demo. 05-01: 'closing a goal with no ? holes' is safe. |
| no | 05 | `open-05-integrator-requests.md` | §4, §6.1 | Place the borrowed figures, whose SVGs all exist now: I9 in 05-01, I21 in 05-02 and 05-03, I7 in 05-04, I149 in 05-06. Add them to front matter; the build warns on five 05 lessons. |
| no | 05 | `open-05-integrator-requests.md` | §5 | math/chapters/05-…/live/RealSignSplit.lean in the Mathlib package, then the 05-03 :::from-math live link. |
| no | 07 | `open-07-01-answers-reference.md` | Restore | Restore the answer list and lesson = '07-01' in 01-st ANSWERS.toml, and drop the README spelling instruction. |
| no | 07 | `open-07-engine-requests.md` | §6 | When rewrite-no-occurrence lands, switch 07-ai1 to 'rw [Nat.add_zero]' with expect error rewrite-no-occurrence. |
| no | 07 | `open-07-gate-answers-reference.md` | Restore table | Restore the answer lists and lesson keys in five protected ANSWERS.toml files, and the gate README 'lesson to revisit' bullet. |
| no | 07 | `open-07-integrator-requests.md` | §3 (restore) | After the rows land, rerun the 25 references and convert the restore-table code spans to {{name}}. |
| no | 07 | `open-07-integrator-requests.md` | §4 | math/chapters/07-…/live/RingCalculations.lean (ring, linarith) in the Mathlib package, then the 07-05 live link. |
| no | 08 | `open-08-integrator-requests.md` | §5 | math/chapters/08-…/live/SumFormulasRing.lean in the Mathlib package, then the 08-02 live link. |
| no | 09 | `open-09-registry.md` | §5 | math/chapters/09-…/live/MathlibSort.lean in the Mathlib package (confirm names on the pin), then the 09-02 live link. |
| no | 10 | `open-10-01-simp-lesson.md` | §2 | After the rows land, turn Nat.gcd, List.length_singleton, List.length_nil, List.append_nil and Nat.dvd_mul_right into {{name}} (restore table). |
| no | 10 | `open-10-01-simp-lesson.md` | §5 | When the constructor rows land, switch 10-01-ex2 and ex2m to 'induction … with \| nil \| cons', rerun the walk, and drop the note. |
| no | 10 | `open-10-02-deciders.md` | §1, §4 | When the 10-02 rows land, turn DecidableEq, DecidablePred and Nat.decEq into {{name}}; add the live link when PrimeByNormNum passes. |
| no | 10 | `open-10-05-automation-hides-the-idea.md` | §4 | Turn List.length_append into {{name}} in 10-05 once the 07-05 row lands. |
| no | 10 | `open-10-gate-answers-reference.md` | Restore | Restore the answer lists and lesson = '10-05' for the gate and twin Part C; write 'the letter' in the READMEs. |
| no | 10 | `open-10-integrator-requests.md` | §4 | math/chapters/10-…/live/PrimeByNormNum.lean in the Mathlib package, then the 10-02 live link. |
| no | 10 | `open-11-integrator-requests.md` | §5 omega wording | Check 10-02's 'omega decides …' wording against chapter 11's demos/RemainderSplit.lean, and say 'usually proves'. |
| no | 11 | `open-11-03-mathlib-live-link.md` | Request | math/chapters/11-…/live/EvenSearch.lean (exact? on an even product) in the Mathlib package, then the 11-03 live link. |
| no | 11 | `open-11-gate-requests.md` | §3 restore | When §3 lands, restore banned = "gate" in 11-ai1's check.toml, and deny tactic-level set_option if it is ever registered. |
| no | 11 | `open-11-integrator-requests.md` | §2 restore | Copy the accepted-answer lists from the header comments back into the 0{1,2,4,5}-st protected ANSWERS.toml, add lesson keys, and drop the 'case counts' sentences. |
| no | 12 | `open-12-01-vacuity-and-answers.md` | §1 restore | When §1 lands, put holds_family back into kills in 01-ex2m/check.toml. |
| no | 12 | `open-12-requests.md` | §15 | When the * row lands, check six_of_two_three (12 * k) in 12-05-ex2m and offer it in hint 3 if it passes. |
| no | 12 | `open-12-requests.md` | §6 | math/chapters/12-…/live/RealQuotient.lean in the Mathlib package, then the 12-03 live link (the law may be quoted then). |
| no | 26 | `open-09-integrator-requests.md` | §6 | When chapter 26 is built, draw its own graph figure (I63b or a new number) instead of reusing the number-line I63. |
| no | CP1 | `open-CP1-integrator-requests.md` | §2 restore | When the rows land, edit the four texts in the §2 table (spec README, REVIEW-ANSWER, REVIEW step 3, QuotaWindows GAP comment in starter and solution). |

## owner-decision (26)

| Blocking | File | Section | Request |
|---|---|---|---|
| yes | `open-01-construct-schedule-round2.md` | 5 | Exempt lane: math-fast lessons (01-00, 02-00) from the AUTHORING §3.7 cap of six new constructs. 01-00 reports 'found 8'. |
| yes | `open-09-registry.md` | Owner ruling | Yes or no: may split be introduced at 09-03 on every path (amends the CURRICULUM §4.12 sentence)? There is no ruling in 0000-owner-rulings.md. On 'no', chapter 09 applies the by_cases/if_pos fallback. |
| no | `open-00-pilot-time.md` | Request | In the first pilot, measure the time to the 00-01 LAB and to the 00-02 Proof Theater. If the theater takes over 15 min, choose FirstProof@s1 as a :::state in 00-01 or move the 00-02 LAB earlier. |
| no | `open-00-requests.md` | §8 | Ratify the 00-04 layout: short form and plain paraphrase in the trunk, long form in :::deeper. Or rule that the long form goes in the trunk with each word defined. |
| no | `open-01-integrator-requests.md` | §2 | Rule that reading a supplied one-line definition with a gloss is allowed before 01-03, or give def a reading-only slot at 01-01. |
| no | `open-01-integrator-requests.md` | §9 | Allow a third commit in lane: math-fast lessons (then place M10 in 01-00), or rule that the fold is the placement question. The current rule is AUTHORING §3.1 'one or two'. |
| no | `open-03-integrator-requests.md` | §6 | Either slots have landed (open-engine-06-12). Decide whether Gate 03 switches to prove-or-refute slots. |
| no | `open-05-integrator-requests.md` | §1 reading-only | Decide whether a reading-only introduction (the 00-03 card for ∧ → ¬ ∀ ∃) counts as introduced for the policy. |
| no | `open-08-ai-statement-lock.md` | Request | Rule whether a proof region may start at the declaration header in AI and review items (shape 2), as an exception to AUTHORING §7.6, or name another route for a statement-lock reveal. |
| no | `open-09-04-split.md` | Proposal | Curriculum owner: split 09-04 into 'partial and fuel' and a new partial_fixpoint lesson, now or when the measured median exceeds 45 min. The integrator then moves the schedule rows and renumbers. |
| no | `open-11-curriculum-notes.md` | §1 | Reword CURRICULUM §4.4 chapter 11 kind (d) to 'true, needs a lemma (perhaps a more general one)'. |
| no | `open-11-curriculum-notes.md` | §4 | Reword the CURRICULUM 11-ai1 segment to 'around a simp that unfolds a recursive function thousands of times'. |
| no | `open-11-mwe-essentials.md` | Request | Curriculum owner: schedule an Essentials MWE card or drill, or move a short MWE section into 11-03 (CURRICULUM asks for it on Essentials). |
| no | `open-12-04-vocabulary.md` | §3 | Decide whether the vacuity probe 'inlines a copy' may count a policy failure as caught, or whether pure-arithmetic implementations are exempt. The engine route is open-12-gate §1. |
| no | `open-CP1-integrator-requests.md` | §3 | Amend the CURRICULUM §4.8 CP1 states column ('a general hypothesis fixed at one value before the proof used it at every value it needed'), or rule otherwise. |
| no | `open-CP1-integrator-requests.md` | §4 | Confirm the reading of 'one written from prose with a witness' as a learner_defs definition pinned by kills, or name another. |
| no | `open-CP1-integrator-requests.md` | §5 | Accept the two-direction paper item (prose to Lean reader, and Lean to paper), or move the Lean-to-paper half to a chapter. |
| no | `open-capstone-essentials-integrator.md` | §2, §5 | One AUDIT-LOG naming convention for capstones (AUTHORING §6 says capstones.md; this build used essentials-capstone.md). |
| no | `open-capstone-essentials-integrator.md` | §4 | Amend CURRICULUM §4.12: the Essentials capstone audits a course-written contract with a canned reply; 'the learner's own contract' stays for the branch capstones. |
| no | `open-engine-06-12.md` | Spec 1 | Add the new check.toml keys (constructs_deny, constructs_deny_by_name, tactics_require, term_only, names_used, forbid_local and one_tactic, plus the 05 keys) to the AUTHORING §7.8 table. Verified absent from AUTHORING.md. |
| no | `open-engine-06-12.md` | Spec 2 | Name ANSWERS.toml as a graded file kind in AUTHORING §5.1 (kinds 2 and 8) and §7.2. |
| no | `open-engine-06-12.md` | Spec 3, 4 | Document the Tactic Predictor 'mode' and the lab-model locations for plausible-proof and mutation-arena in AUTHORING §7.13 and §10.5. |
| no | `open-engine-06-12.md` | Spec 5 | Ratify that registry entries may precede their schedule rows ('registered, waiting for a schedule row'). |
| no | `open-engine-06-12.md` | Spec 6 | Engine size is about 12,600 lines, over the §16.1 budget of 12,000. A review per §16.1 step 5. |
| no | `open-site-front-door-and-labs.md` | §1 | Ratify the new lesson syntax (:::lab goal-tree, :::tree dead=, :::lab evaluation-stepper, :::lab plausible-proof, {{time}}, {{fact … line}}) into AUTHORING, or name changes. |
| no | `open-site-front-door-and-labs.md` | §4 | Accept a static (non-sticky) repo strip below 760 px as a deviation from AUTHORING §10.2, or ask for another fix. |

## obsolete (31)

| Blocking | File | Section | Request |
|---|---|---|---|
| no | `open-00-requests.md` | §13 | Proof Theater rail overflow at 390 px: the integrator verified it is fixed. |
| no | `open-00-requests.md` | §16, §29 | Resolved by the engine owner (path --lens parsing, raw log for value items). |
| no | `open-00-requests.md` | §25 | Record of register rows changed in chapter 00. Nothing to do. |
| no | `open-00-requests.md` | §5 ext (constructs wording) | Value items now print 'constructs within the 00-05 policy' (verified with 00-ai1 --reference). |
| no | `open-00-requests.md` | §9 | Record only: the I1 misread is already fixed. |
| no | `open-01-02-construct-count.md` | Cause 1 | The duplicate Nat was removed from the 01-02 row by the integrator pass. |
| no | `open-01-05-my-proofs.md` | Request | The template shipped, and 01-05 now starts with ./prove my-proofs init (chapter applied). |
| no | `open-01-integrator-requests.md` | §1, §3-§6 | Applied or accepted in the integrator pass: M51, M67 and M86 placed in 01-00; demo notations accepted; figures and promises checked. |
| no | `open-02-05-front-matter-and-figures.md` | §3, §4 | I153 is drawn and placed; the new demo is a record only. |
| no | `open-02-06-do-requests.md` | §1 | doIfProp is registered (engine half of open-02-registry). The other do kinds are in the open-02-registry rows. |
| no | `open-02-requests.md` | §1, §2, §7 | Message kinds, hidden-check wording and the stepper were resolved by the engine owner. The stepper switch is tracked in open-02-integrator §5. |
| no | `open-02-requests.md` | §3, §6 | Borrowed figures I147 and I153 are placed; §6 is a record. |
| no | `open-03-engine-requests.md` | §1-§3 | Kinds, plausible-proof data and the stepper format were resolved and applied. |
| no | `open-03-integrator-requests.md` | §2, §4, §5 | Figure IDs registered, chapter 04's assumptions kept, SAFE wording settled. |
| no | `open-04-engine-messages.md` | §2 | The pass line now says 'kept unused on purpose' with no count (Hypotheses.lean:87). |
| no | `open-04-engine-requests.md` | §1, §4 | assumption-failed and show-failed kinds exist; §4 asks for nothing. |
| no | `open-04-gate-skill-checks.md` | Request 1-6 | All six skill checks were implemented by the engine owner; the spec wording is in open-engine-06-12. |
| no | `open-04-integrator-requests.md` | §2-§7, §9 | Records, superseded items or duplicates: I7 drawn, local tags accepted, graded picks landed, §7 covered by the 01 rows. |
| no | `open-07-02-construct-count-and-answers.md` | §1 | 07-02 no longer has a cap error (it now lists four items); the registry-count request lives in open-01-02. |
| no | `open-08-02-positional-names.md` | Request | Decided by the chapter (option a); no request remains. |
| no | `open-08-04-restore.md` | Item 1 | 06-01 is built; the {{lesson 06-01}} links are applied. |
| no | `open-08-gate-builder.md` | §3, §4 | Shape 2 is applied (pending the ruling in open-08-ai-statement-lock); the twin redesign is a record. |
| no | `open-09-08-sorted-wording.md` | Request | No action needed: chapters 08 and 09 agree on 'non-decreasing'. |
| no | `open-09-engine-requests.md` | §3 | A note only: the #[…][i]! panic message is not pinned. |
| no | `open-10-03-grind-lesson.md` | §3-§6 | Duplicates of the rows, the answers under --reference and the grind-failed kind, each tracked in its canonical file. |
| no | `open-11-curriculum-notes.md` | §2, §3, §5 | Records of chapter choices (hook name, fixed refund, twin). |
| no | `open-11-engine-requests.md` | §3 | Record: figure block I1100-I1109. |
| no | `open-11-gate-requests.md` | §5-§8 | Records: cheats/ layout, departures, leak list, fixer changes. |
| no | `open-CP1-integrator-requests.md` | §7 | Coverage of chapters 00 to 07 was fixed in the review round. |
| no | `open-CP2-requests.md` | §11 | Record: the placement data is already present. |
| no | `open-site-front-door-and-labs.md` | §2 (plausible generator) | ./prove dev labs writes the plausible-proof data (open-03-engine §2, resolved). |
