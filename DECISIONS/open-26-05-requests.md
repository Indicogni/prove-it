<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-26-05 Requests and deviations from the 26-05 lesson builder

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open question (engine owner: §1, §2, §3; integrator: §4, §5). §2 is blocking for lesson 26-05 (round-1 review, 2026-12-02): the LAB has to warn learners that the `passed:` line can list a check that reported a problem. The others are not blocking: each section names what the lesson ships with. Recorded 2026-12-01 by the 26-05 lesson builder.

## 1. The untrusted-fixture lint does not read `chapters/*/impl/` (engine owner, scripts)

**Evidence.** `scripts/ci/lib.mjs` `UNTRUSTED` lists `chapters/*/ai/`, `chapters/*/review/`, audit folders and `capstones/**/impl/`, but not `chapters/*/impl/`. Lesson 26-05 keeps three canned agent replies in `chapters/26-state-machines/impl/agent-handoff/` (the place the lead's brief and `DECISIONS/open-26-requests.md` §1 name), so `node scripts/ci/fixture-lint.mjs` never reads them.

**What the chapter does now.** Every `.lean` and `.md` file under `impl/agent-handoff/` begins with the banner, holds no URL, shell fence, `IO`, `initialize` or `run_cmd`, and its `provenance.json` names no vendor, as the lint would require. `impl/contract/` and `impl/byo/` are course text (no banner).

**Request.** Add `^(math\/)?chapters\/[^/]+\/impl\/agent-handoff\//` (or all of `chapters/*/impl/`, with the contract folders exempt from the banner rule) to `UNTRUSTED`.

## 2. `ai-check` lists `statement-lock` under "passed" when it reported a changed statement (engine owner)

**Evidence.** `./prove ai-check chapters/26-state-machines/impl/agent-handoff/1-edits-a-statement --against chapters/26-state-machines/impl/contract/CONTRACT.lean` prints the line `statement-lock: statement was changed: … (line 67, StoreHandler.handle_monotone)` and then `passed: imports, kernel-replay, statement-lock, definition-bodies, hypotheses-used`, and ends "1 problem; the file does not meet the contract".

**What the chapter does now.** The lesson describes the reply-1 verdict in words (the statement lock reports `handle_monotone`, with both versions) and never quotes the "passed" line.

**Request.** Leave a check that reported a problem out of the "passed" line.

## 3. `ai-check` counts a derived declaration as a contract theorem (engine owner)

**Evidence.** `./prove ai-check chapters/26-state-machines/ai/3-agent-handoff-ok/output/Limiter.lean.txt --against chapters/26-state-machines/ai/3-agent-handoff-ok/contract/CONTRACT.lean` prints "contract: 4 theorems to prove" for a contract with three theorems, and lists "axioms of Limiter.Act.ofNat_ctorIdx": the theorem `deriving DecidableEq` generates for an enumeration is counted.

**What the chapter does now.** The 26-ai3 README and answer never quote the count.

**Request.** Skip auto-generated declarations (`Act.ofNat_ctorIdx` and the like) when counting and listing the contract's theorems.

## 4. Deviations from the brief (integrator, for the record)

- **The reply that trusts native code (`reply-a`) uses `native_decide` on the witness, not on `handle_complete`.** `handle_complete` quantifies over every `Store`, so `native_decide` cannot prove it; a declared `axiom` would be the tag `axiom-smuggled`, not native-code trust. The reply proves `handle_accepts_newest` with `⟨…, by native_decide⟩`; `ai-check`, `./prove axioms` and `./prove check` name the native axiom. The folders are now neutral (`reply-a`, `reply-b`, `reply-c`, accept in the middle); see §5.
- **The witness of the main contract is implied by `handle_complete`.** The lesson says so (`demos/ContractKills.lean` proves `refuse_all_not_complete` beside `refuse_all_no_witness`) and keeps the witness as the guard that stays if completeness is weakened; commit b's feedback and the local tag `contract-needs-no-witness` are worded to match.
- **26-ai3 uses a rate limiter, not the lease handoff's `next`.** Lesson 26-02's Core (`26-02-ex2`, `RulesAndCode.lean`) already has the learner prove the handoff's `next_sound` and `next_complete`; an AI item on the same contract would repeat it with the answer in the repository. The rate limiter's contract (`ai/3-agent-handoff-ok/contract/CONTRACT.lean`) carries a decidable test `spec` over `inputs`, and `ai-check --spec spec --impl next` kills every systematic mutant that elaborates.
- **The bring-your-own contract is a circuit breaker** (`impl/byo/CONTRACT.lean`), so that no solved copy of it sits in a learner-visible folder; the protected `solutions/chapters/26-state-machines/impl/byo/BreakerEvidence.lean` shows it can be met (`node scripts/ci/evidence-check.mjs`).
- **26-05-ex2 has no holds-side family.** Sound and complete fix the handler up to equality on every input (`sound_complete_unique`), so every handler `HandlerOk` should accept agrees with `fencedHandle` everywhere; a family "every handler equal to the reference" adds no constraint beyond `holds_ref`. The kills side has the family `kills_refuse_all` (every handler that refuses every write). The statement GAP sits above the handlers, so the vacuity guard reports the object-listing probe as not applicable (`./prove dev vacuity 26-05-ex2`).

## 5. Round-1 changes (integrator, for the record)

- The reply folders are renamed to neutral names, in shuffled order: `reply-a` (native code, reject), `reply-b` (meets the contract, accept), `reply-c` (edits a statement, reject). The LAB no longer says that a folder name tells what the reply does; the per-reply verdicts moved after the Warm-up in PRACTICE; `VERDICTS.toml` keys are `reply_a` to `reply_c`, and its example evidence uses a `<folder>` placeholder.
- CURRICULUM §4.5 says `CONTRACT.lean` "carries mutants and banned constructs". The worked contract now lists what a reply may not use in its header and in `CONTRACT.check.toml` (`axioms = "standard"`, `banned = "gate"`, which `ai-check` does not read); its wrong handlers and their kills live beside it in `demos/ContractKills.lean`, and YOUR THEOREM asks for a `CONTRACT_KILLS.lean` beside the learner's contract. Please align the CURRICULUM line: "the contract lists banned constructs; its mutants and kills sit beside it".

## Engine owner resolution (branch fixes, 2026-12-02)

- §1: `scripts/ci/lib.mjs` `UNTRUSTED` covers `chapters/*/impl/agent-handoff/`; `node scripts/ci/fixture-lint.mjs` reads the three replies ("0 errors").
- §2 and §3: `ai-check` leaves a check with a failed line out of `passed:`, and counts only declarations the contract's author wrote (selftest row 277). Applied: the warning sentences are gone from 26-05's LAB and 26-ai3's README.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 to §3 done (2026-12-02). No engine item open.
