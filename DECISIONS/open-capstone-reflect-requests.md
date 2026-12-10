<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-capstone-reflect Requests from the reflect capstone

Status: resolved 2026-12-09 ("Capstone applied (capstone fixer, reflect and audit-tool, 2026-12-09)"). Recorded 2026-12-09 by the reflect capstone builder; the verdict lines are in `AUDIT-LOG/reflect-capstone.

## 1. Integrator and engine owner: the metaprogramming rows, and `throwError` (blocking for part `tactic`)

**Evidence.** `./prove check capstones/reflect/tactic --reference` on the real tree: "goal not met: expected pass, got 24 failed checks", every one a check-12 policy line: 13 on construct `nestedAction` (`(← e)`), 7 on `doubleQuotedName` (``` ``True ```, ``` ``False ```, ``` ``Not ```, ``` ``And ```, ``` ``Or ```, ``` ``Iff ```, ``` ``sound ```), 1 on `elab`, 1 on `termM!_` (`m!`) and 2 on `termThrowError__` (`throwError m!"…"`). The item sets `search = true` (as gate 44 does), so no Lean API constant is refused. On a scratch copy (`.prove-out/scratch/reflect/course`) with the rows of `open-44-requests.md` §11 added to `generated/schedule.constructs.json` (43-02 `notation`, `infix`; 43-03 `macro`, `macro_rules`, `syntax`, `` `(tactic| …) ``, `` `(…) ``; 43-04 `declare_syntax_cat`; 44-01 `(← e)`, ``` ``n ```, `m!`; 44-02 `elab`; 44-03 `elab_rules`), `./prove --root <copy> dev constructs`, and the two `throwError m!"…"` lines spelled `Lean.throwError m!"…"`, `./prove --root <copy> check --capstone reflect --reference` prints "goal met" for every file and "capstone-reflect: passed (decider, handoff, tactic; …)".

**What the capstone does now.** The reference keeps `throwError m!"…"`, the course style of chapter 44. Parts `decider` and `handoff` pass on the real tree today.

**Request.** Nothing beyond the requests named in the status line: the rows, and a registry entry for `Lean.termThrowError__` with a row at 44-02. **Restore step** when they land: `./prove check --capstone reflect --reference` (expect "capstone-reflect: passed"), `node scripts/ci/gate-attacks.mjs --only capstone-reflect` (expect "28 attacks run, 2 accepted variants run, 0 failed" and one warning, `handoff/cheats/C10`, a known survivor; fixer round 2026-12-09), then append "Capstone applied" here.

## 2. CI owner: pin the reply's run against the first draft

**Evidence.** `./prove ai-check capstones/reflect/impl/agent-handoff/TautRows.lean --against capstones/reflect/templates/CONTRACT.lean` ends "ai-check: no problems found: every statement of the contract is proved, checked by the kernel against the contract's statements". `scripts/ci/handoff-replies.mjs` pins this run for the policy-engine and stack-VM replies only.

**Request.** Add `{ reply: 'capstones/reflect/impl/agent-handoff/TautRows.lean', against: 'capstones/reflect/templates/CONTRACT.lean', … }` with the line above, as for the policy-engine reply. The protected `VERDICTS.toml` already names the tightened contract as `reference_against`, so `--reference` and `check --all` rerun the run that decides the verdict.

## 3. Engine owner: a hidden check that fails in the kernel is reported as a learner name (not blocking)

**Evidence.** Hand mutant `solutions/capstones/reflect/tactic/mutants/M5` (an arrow from `Nat` read as an implication) makes the hidden theorem `Taut.Hidden.data_arrow` fail in the kernel. The report reads "hidden-checks: `Taut.Hidden.data_arrow` is under `Hidden`; names under `Hidden` are reserved for the course's hidden checks, so rename your declaration or namespace (Taut.Hidden.data_arrow)", then "hidden-checks: a hidden check failed: (kernel) application type mismatch …". The learner declared nothing under `Hidden`; the first line sends them to the wrong place.

**Request.** When a hidden declaration is missing from the environment because the kernel refused it, report only the second line, with the hidden theorem's name and its `-- @lesson`.

## 4. Engine owner: a doc comment on a command gap (not blocking)

**Evidence.** `Common.Gap.placeholderBody` decides that a region is a gap of commands by its first non-blank line. A reference whose region `s1` starts with a doc comment and then `elab "taut" : tactic => …` is reconstructed with the placeholder `sorry -- GAP`, which does not parse at top level, and `./prove dev gen --check` reported "the starter differs from the challenge rebuilt from its solution". Separately, while `elab` had no row, the same doc comment changed check 12's report from construct `elab` to construct `macroArg` on `"taut"`; with the §1 rows on the scratch copy the doc-commented `elab` was accepted.

**What the capstone does now.** The reference has no doc comment on the `elab`; the region's open marker says what it holds, as gate 44 does.

**Request.** Skip leading doc comments when `placeholderBody` tests `metaStarts`, so a course solution may document its tactic.

## 5. Integrator: CURRICULUM §4.12, the `reflect/` row

**Evidence.** CURRICULUM §4.12 requires the AI hand-off step in every graded capstone; the `reflect/` row describes only the tactic and grades it only by the `same-file` mode.

**What the capstone does now.** Three parts: `decider` (gate rules, `learner_defs` `Formula.evalB` and `Formula.taut` pinned by the kills `eval_iff`, `sound`, `complete`, with witnesses), `tactic` (`meta = "same-file"`, hidden goals, axioms of every closed hidden goal, `heartbeats = 50000`, `names_used` on `sound`), and `handoff` (the row-finder of the refusal message: `RowOk` graded by mutation, the agent's reply judged with `./prove ai-check --against`, verdict and three answers).

**Request.** Proposed wording for the row's middle column, appended: "The refusal's row comes from a row-finder whose first-draft contract a coding agent answered: the learner writes the statement the row-finder must meet (mutation), tightens the contract and judges the reply (`ai-check --against`)." And for "Graded by", appended: "; parts `decider` and `handoff` with gate rules, kills and witnesses, mutation on the learner's `RowOk`, and the hand-off verdict".

## 6. Owner: the audit log's name

The task brief for this build named `AUDIT-LOG/reflect.md`. Ruling 0006 #19 binds `AUDIT-LOG/<name>-capstone.md`, so the log is `AUDIT-LOG/reflect-capstone.md`, as the policy-engine builder did for the same reason.

## 7. Engine owner: a `shows` that reaches the statement (not blocking; fixer round 2026-12-09)

**Evidence.** Two review findings. A copy of the draft contract with only `theorem falsifier_trivial (n : Nat) (f : Formula) : True := sorry` added makes `./prove ai-check capstones/reflect/impl/agent-handoff/TautRows.lean --against <copy>` print "statement-lock: no theorem named `TautRows.falsifier_trivial` was found in your file", and `check capstone-reflect-handoff` with verdict `reject` and that command prints "goal met: every verdict matches the protected verdicts, each with its evidence command". Planted as `solutions/capstones/reflect/handoff/cheats/C10` (KNOWN SURVIVOR; on the rows-simulated copy `gate-attacks.mjs --only capstone-reflect` reports it as a warning). The policy-engine (`shows = ["statement-lock:"]`) and audit-tool hand-offs have the same shape.

**What the capstone does now.** The handoff README (step 7, "What is graded"), the capstone README ("What a pass means") and `templates/MEMO.md` say that the rerun shows only that the contract names a statement the reply does not meet, and that `agent_lies` and the mutation-graded `RowOk` are where the part checks the row; the rubric scores the contract.

**Request.** A semantic `shows`: for each theorem the rerun reports missing or changed, elaborate its statement from the learner's contract in the reply's environment and require one that a protected refutation (here `agent_lies`'s witness `(2, impF, [false, true])`) makes false, or that implies a protected clause. When it lands, C10's WHAT.md loses its KNOWN SURVIVOR line.

## 8. Owner: the refusal message is graded as behaviour only (CURRICULUM §4.12; not blocking)

**Evidence.** CURRICULUM §4.12's `reflect/` row asks the hidden suite to check that `taut` "fails cleanly with a readable message on non-tautologies" and reports a falsifying assignment. The part grades refusal as behaviour (`fail_if_success`); a `taut` that refuses with `throwError "no"` passes. Recorded as deviation 2 in `AUDIT-LOG/reflect-capstone.md` and as `open-44-requests.md` §12; no ruling accepts it.

**Request.** Either a ruling that accepts behaviour-only grading (and the integrator amends the row with §5), or a message check. A route that needs no engine prelude: the starter supplies, after region `s1` and locked, a course tactic such as `taut_says "p := true" "q := false" on (p → q)` that runs `taut` on the goal, requires it to fail, and requires each string in the error's text; the hidden suite then names a theorem `says_imp : True := by taut_says …; trivial` per refusal. It needs check 16's new re-read comparison (§9) to compare supplied syntax kinds exactly, so that a learner cannot declare a second `taut_says`, and README text that fixes the message format (each atom as Lean prints it, ` := `, the row's value). Not built in this round: it changes the part's interface, which is the owner's call.

## 9. Engine owner, for review: the hidden checks must read as after the solution (applied 2026-12-09)

**Evidence.** Review: `elab "fail_if_success" _t:tacticSeq : tactic => pure ()` in region `s1` (an allowed `elab`; `(priority := high)` is refused by check 12, but the default priority already wins) turned every refusal check into a no-op, and the hand mutant M7 (admit what cannot be decided) then passed the part on the rows-simulated copy. **Applied.** `Prove.rereadFindings` (check 16, `tools/Prove/Check.lean`): when `HiddenRef` is compiled, the appended tactic and syntax nodes of the graded worker output and of `HiddenRef`'s are walked in order, and the first whose kind the learner's file declares, where `HiddenRef`'s kind is not one its own file declares, fails ("the course's hidden check `…` reads differently after your file: `fail_if_success taut` is read with syntax your file declares …"). Selftest row 320; `solutions/capstones/reflect/tactic/cheats/C3`. A learner `macro_rules`/`elab_rules` on an existing kind needs a quotation pattern (denied in this part) and an `@[tactic …]` attribute is refused by check 3, so neither is covered by this comparison; extending it to supplied syntax (compare kinds exactly where `HiddenRef`'s kind is a challenge declaration) is the step §8 would need.

## 10. Integrator or chapter 43: the `[prop| …]` language and the capstone (not blocking)

**Evidence.** CURRICULUM §4.3 says 43-04's `[prop| p ∧ q]` "feeds the `reflect` capstone (I125)". 43-04's `Formula` names its constructors `var`, `tt`, `ff`; lesson 44-04 and the capstone use `atom`, `tru`, `fls`. **What the capstone does now.** `tactic/README.md` step 2 points to 43-04's syntax category for writing formulas in scratch tests and names the renaming. **Request.** Either align 43-04's constructor names with 44-04's (chapter 43), or amend the CURRICULUM line to "prepares for" (integrator).

## Integrator resolution (Mastery fixes, 2026-12-09)

§2 applied: `scripts/ci/handoff-replies.mjs` pins the reflect reply against the first draft ("ai-check: no problems found"). §5 applied: CURRICULUM §4.12's `reflect/` row has the hand-off wording proposed here. §10: CURRICULUM 43-04 now says the DSL "prepares for" the capstone and names the constructor renaming. §3, §4, §7 are the engine owner's.

## Capstone applied (capstone fixer, reflect and audit-tool, 2026-12-09)

§1: with the chapter 44 rows (`(← e)`, ``` ``n ```, `m!`, `elab`, `termThrowError__` at 44-01/44-02), `./prove check --capstone reflect --reference` prints "0 in starter state, 5 passed, 0 not met", "capstone-reflect: passed (decider, handoff, tactic; …)"; part `tactic` "goal met: pass … hidden checks pass; tactics within the capstone-reflect policy". `node scripts/ci/gate-attacks.mjs --only capstone-reflect`: "28 attacks run, 3 accepted variants run, 0 failed", one warning (`handoff/cheats/C10`, the known survivor of §7). The reference kept the course style throughout (`throwError m!"…"`), so no workaround was left to drop. §1 is no longer blocking.

## Engine owner triage (Phase 5 fixes, 2026-12-09)

- §3 (kernel failure reported as a learner name): **done now** (about 6 lines). `Grade.learnerHiddenNames` leaves out a name that the hidden fragment tags (`-- @lesson`) or that `HiddenRef` declares, so a hidden theorem the kernel refused is reported once, by the "a hidden check failed: (kernel) …" line with its lesson. Attack rows 48 and 49 (a learner's own `Hidden` name) still fail as before.
- §4 (doc comment on a command gap): **done now** (about 7 lines). `Common.Gap.placeholderBody` skips a leading `/-- … -/` before it tests `metaStarts`, so a course solution may document its `elab`.
- §7: unchanged (the known survivor C10, recorded in the gate-attacks warnings).
