<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-26 Requests from the chapter 26 lead

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open question (engine owner: §1, §3, §5, §6; integrator: §2, §4). §1 is blocking for lesson 26-05 (round-1 review, 2026-12-02): the lesson cannot show `ai-check` output from a generated source. The others are not blocking: each section names the workaround the chapter ships with. Recorded 2026-12-01 by the chapter 26 lead.

## 1. `./prove ai-check` output as generated data (engine)

**Evidence.** `./prove ai-check capstones/essentials/impl/agent-handoff --against capstones/essentials/audit/contract/CONTRACT.lean` prints the per-theorem axioms, the banned-construct lines and the statement-lock advice, but `tools/ARCHITECTURE.md` ("`./prove ai-check`") says "The output is for the terminal; no site data is generated from it". Lesson 26-05 (CURRICULUM §4.5) is built around `./prove ai-check --against CONTRACT.lean` on three canned agent replies, and AUTHORING §9.7 and §12.2 forbid quoting that output by hand.

**What the chapter does now.** 26-05 shows each reply's own `./prove check` output where an item or demo produces one (`:::expected`), shows the consequence of an edited statement through `demos/EditedStatement.lean` (`:::read-the-error`, a caller written against the contract fails with an application type mismatch), and asks the learner to run `./prove ai-check` in the terminal and record the verdict in the Warm-up's `VERDICTS.toml` (evidence `ai-check`, graded against the protected file). The prose describes what `ai-check` reports in words, never in its own lines.

**Request.** Let `./prove dev facts` run `ai-check` for a fixture that declares it, for example a sidecar `<Stem>.aicheck.toml` with `against = "<course path of the contract>"` (optional `spec`, `impl`) beside a file under `chapters/<NN>/impl/**`, and write the normalised output to `generated/out/<key>.aicheck.txt`, so a lesson can show it with `:::expected <key>.aicheck` (or an equivalent key the engine prefers). The 26-05 builder then replaces the prose descriptions with the generated output.

## 2. Where the bring-your-own-assistant contract lives (integrator)

**Evidence.** AUTHORING §4.11 and §6 place the optional exercise's contract at `ai/byo/CONTRACT.lean` and its vendor-neutral prompts at `ai/prompts/`. Neither folder exists on `v2`, and both are global (§16.1: builders edit only their chapter).

**What the chapter does now.** The 26-05 builder writes the chapter's draft at `chapters/26-state-machines/impl/byo/CONTRACT.lean` (with its `CONTRACT.check.toml`, `expect = "sorry"`) and the prompt text at `chapters/26-state-machines/impl/byo/PROMPT.txt`, and the lesson points there.

**Request.** Create `ai/README.md`, `ai/byo/` and `ai/prompts/` (or rule that a chapter-local `impl/byo/` is the home), then move the two files; 36-05 and 45-04 need the same folders.

## 3. A message kind for "Too many variable names provided at alternative" (engine)

**Evidence.** `chapters/26-state-machines/demos/CasesIndexNames.lean`: `cases ha with | deliver s hd => rfl` on `ha : Step s Act.deliver t` reports "Too many variable names provided at alternative `deliver`: 2 provided, but 1 expected", because `cases` has already put the goal's `s` in that place. `generated/lean-kinds.json` has no kind for it, so the demo pins the message with `#guard_msgs` and cannot feed a `:::read-the-error`.

**What the chapter does now.** 26-01 explains the message in REASON from the pinned demo; its `:::read-the-error` uses `demos/ReachableNoDecide.lean` (`failed-to-synthesize`).

**Request.** A probe in `tools/registry/core/Kinds.lean` for this message (kind name of the engine owner's choice, for example `alternative-too-many-names`). Not blocking.

## 4. The first-time lesson 26-00 and the per-lesson exercise rules (integrator, owner)

**Evidence.** CURRICULUM §4.5 says 26-00 has "no Lean". AUTHORING §7.10 asks every lesson from chapter 04 on for a Warm-up, a Core and a read-the-proof-state item, §3.1 requires `:::read-the-error` in every lesson from chapter 04 on, and the `explain` prompt sets name either proofs or code. No first-time lesson exists yet to copy (23-00, 35-00 and 36-00 are built in parallel).

**What the chapter does now.** 26-00 has a Warm-up and a Core that are answers-only items (`ANSWERS.toml` against a protected copy, a format the engine grades with no Lean file: `tools/selftest/course/chapters/05-selftest/exercises/06-ex3-answers/`), questions about a message timeline. It has no read-the-state item and no `:::read-the-error`, and it uses `explain: program`, with the "code" of the prompts read as the protocol on the timeline. Each deviation is recorded in `AUDIT-LOG/26.md` with this reason.

**Request.** Rule, once for every first-time lesson without Lean (23-00, 26-00 and, if they have none, 35-00 and 36-00): the read-the-state item and `:::read-the-error` are waived, and which `explain` set applies. If the lint enforces either rule, add the waiver to it.

**Lens pair (round 1, 2026-12-02).** 26-00 also has no `:::two-handed` lens pair: it is a first-time lesson on the Math and Both lenses only (CURRICULUM §4.5), and its words have no Lean form to pair with a mathematical one. The waiver is recorded in `AUDIT-LOG/26.md` (26-00 entry and the round-1 fixer entry); please include it in the ruling.

## 5. A vocabulary entry for a structure admits its projections (engine)

**Evidence.** Round-1 review of `26-05-ex2`: a `HandlerOk` restricted to `s.issued = 2` passed, because `vocabulary` lists `HandlerSpec.Store` and the check then accepts `Store.issued`. Removing `HandlerSpec.Store` from the list, on a scratch copy, makes the reference fail: "`HandlerOk` uses `HandlerSpec.Store`, a definition the exercise supplies that its vocabulary does not include".

**What the chapter does now.** The kills now include two families over every state (`kills_incomplete`, `kills_unsound`) and a second reference handler (`holds_nested`), so a statement restricted to some states cannot prove them. `HandlerSpec.Store` stays in the vocabulary.

**Request.** Let `vocabulary` name a structure type without admitting its field projections (for example `Store` admits the type only, and `Store.issued` must be listed), or add a `vocabulary_deny` list.

## 6. A friendlier message for an `#eval` the checker does not run (engine)

**Evidence.** `./prove check 26-02-ex1` prints "this `#eval` was not run while your file was checked: it runs `getObjTagNat`, which can do `IO` (it could read or write files) …" for `#eval check withRegrant allActs twoLeaders start 50`, a pure computation (§1 of `DECISIONS/open-26-02-requests.md` asks to allow it). Learners without an editor read the warning as an error, and the value never shows in the terminal.

**What the chapter does now.** The READMEs of `26-02-ex1` and `26-02-st` say the warning is expected and harmless and give `./prove live <file>` as a fallback that runs the file in the browser.

**Request.** Until the guard allows constructor-tag primitives, word the warning as "not run by the checker; your editor runs it, or `./prove live <file>`", and print the value when the `#eval` is pure.

## 7. Review 26 and the objects message (engine, for the record)

**Evidence.** The round-1 reviewer reported a contradictory "objects" against "vocabulary" message for `26-review`. On this round's model (`./prove dev vacuity 26-review`) the three lines are consistent: always true and always false are caught, and listing the objects is "not applicable (the objects are defined after `canInstall` …)".

**What the chapter does now.** `Shard.primaries` stays in the vocabulary on purpose: the planted flaw reads it, and a vocabulary refusal of the shipped starter would name the flaw before the learner finds it. The new locked `install_enabled` refuses any guard that waits on the primaries or the controller.

**Request.** None now; reopen with the message text if it reappears.

## Site owner, 2026-12-02 (branch round): resolution

§4: the read-the-error waiver landed (`open-26-00-read-the-error-lint.md`).

## Integrator, branch fixes (2026-12-02)

§2: `ai/README.md`, `ai/byo/` and `ai/prompts/` exist. The 26-05 contract moved to `ai/byo/26-05/CONTRACT.lean` (with its `CONTRACT.check.toml`, which `./prove check --all` now checks), its prompt to `ai/prompts/26-05.txt`, and the protected evidence to `solutions/ai/byo/26-05/BreakerEvidence.lean`; 26-05 points there.

## Engine owner resolution (branch fixes, 2026-12-02)

- §1: `./prove dev facts` runs `./prove ai-check` for a fixture with a sidecar `<Stem>.aicheck.toml` (`against`, optional `spec` with `impl`) and writes `generated/out/<key>.aicheck.txt`. Sidecars added for `impl/agent-handoff/reply-a|b|c/StoreHandler` and `ai/3-agent-handoff-ok/output/Limiter`; 26-05 shows reply-c's output with `{{output 26-state-machines/impl/agent-handoff/reply-c/StoreHandler.aicheck}}`.
- §3: kind `alternative-too-many-names` generated; `demos/CasesIndexNames.lean` may switch to it.

## 8. CURRICULUM §4.5 rows for 26-00 (integrator)

Recorded 2026-12-02 by the chapter 26 fixer, round 3. Not blocking.

**Evidence.** The round-3 review found that the gate (two-phase commit, replica, coordinator, config service) and 26-ai1 (config versions, resync, rolling back) used words no 26 lesson taught. 26-00 now has a trunk section, "Two-phase commit, in one timeline", three new rows in its word table, and the chapter README's "Assumed knowledge" lists the words.

**Request.** In CURRICULUM §4.5, chapter 26: add "replicas, two-phase commit, config versions" to the "Assumed knowledge" line, and to the 26-00 row add "replicas and two-phase commit (coordinator, prepare and decide phases), config versions, resync and rolling back, as one table timeline".

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1, §3 done; §6 done with open-26-02-requests §1 (`getObjTagNat` no longer counts as I/O). §5 (a vocabulary entry for a structure without its projections): **deferred, later**. Reason: `vocabulary_deny` removes logical-core names only, so this needs a new key; 26-05-ex2's extra kills close the gap meanwhile, and no Mastery chapter uses a learner vocabulary.
