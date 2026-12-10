<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-23-gate Requests from the gate builder of chapter 23 (gate, twin, review, AI item, Mixed item)

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open. Nothing here is new blocking work: the blocking requests are `open-23-integrator-requests.md` §1 (construct rows) and, for the wording of one mutant's message, `open-23-engine-requests.md` §3. §1 is for the 23-05 lesson builder or the integrator, §2 and §3 for the engine owner. Recorded 2026-12-02 by the chapter 23 gate builder.

## 1. Lesson text that names these items (23-05 lesson builder, or integrator)

**Evidence.** `chapters/23-bits/lessons/05-what-each-decider-trusts.md`, PRACTICE, "Off the clock": "The Mixed item `23-mx` brings back the `.toNat` route on a 64-bit checksum." The item, `exercises/mx-an-8-bit-checksum/Checksum8.lean`, is an **8-bit** additive checksum over `List UInt8` (the shared notes fix `checksum : List UInt8 → UInt8`). No lesson names `23-review` yet.

**What the chapter does now.** Nothing: the lesson file is not the gate builder's.

**Request.** In 23-05's "Off the clock" paragraph: replace "on a 64-bit checksum" with "on an 8-bit packet checksum, by induction over the payload", and add one sentence for the review, for example: "The review `23-review` is a teammate's specification for the log index's midpoint helper; find the wrong version it lets through before you read the proof." (The review follows the policy of 23-05, the chapter's last lesson; its flaw needs 23-02's midpoint bug and 23-04's `.toNat` proof.) Gate 23 is already named in 23-04's REASON and in `CONCEPTS.md`.

## 2. A starter that "survives spec" does not name the survivor (engine owner)

**Evidence.** `./prove check 23-review` on a scratch copy with the 23 construct rows added by hand prints `starter state: as shipped, as expected (survives spec); fill the GAP regions next` and no mutation line. The same file with only the two `-- GAP` markers deleted prints `mutation: \`spec\` still accepts a wrong version of \`midSafe\`: Uses the textbook midpoint \`(lo + hi) / 2\`: …`. `./prove check 12-review` behaves the same way, while `chapters/12-honest-statements/review/REVIEW.md` step 1 says the report "names each one the statement still accepts".

**What the chapter does now.** `review/REVIEW.md` step 1 tells the learner to delete the two markers (and nothing else) and run the check again to see the survivor's description.

**Request.** In the starter state of an item whose `expect` is `survives <spec>`, print the surviving hand mutants' `WHAT.md` lines under the starter line, as the goal run does. Then 23's REVIEW.md step 1 can drop the "delete the markers" detour (restore: one sentence in `review/REVIEW.md`).

## 3. `witness_applies` cannot tie a witness to a theorem without hypotheses (engine owner, not blocking)

**Evidence.** Both locked theorems of the gate (`canTransfer_wraps`, `safeTransfer_iff`) and of the twin (`bump_wraps`, `satAdd_toNat`) have no hypotheses. The hidden witnesses apply them through `Iff.mpr` (`approved_witness : safeTransfer 100 50 30 20 = true := (safeTransfer_iff 100 50 30 20).mpr (by decide)`) and `Eq.trans` (`saturates_witness`). `Grade.proofHead?` (tools/Grade/Witness.lean) returns `Iff.mpr` and `Eq.trans` for these, so `witness_applies` would fail them.

**What the chapter does now.** `witness = ["approved_witness"]` and `witness = ["saturates_witness"]` without `witness_applies`. They are course text in `Hidden.lean`, so a learner cannot replace them with a bare `decide`; their job is to show the theorem says something at a concrete approved transfer, not to show satisfiable hypotheses (there are none).

**Request (optional).** Let `proofHead?` look through `Iff.mp`, `Iff.mpr`, `Eq.trans`, `Eq.symm` and `Eq.mp` to their first explicit argument, so such a witness can carry `witness_applies`.

## Chapter applied (integrator, 2026-12-02)

§1 applied: 23-05 PRACTICE, "Off the clock", now names the Mixed item as "an 8-bit packet checksum, by induction over the payload" (the reference proves `checksum_toNat` by `induction bs`) and adds one sentence naming `23-review`. §2 and §3 stay open with the engine owner.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §3 done (`witness_applies` looks through `Iff.mp`, `Iff.mpr`, `Eq.mp`, `Eq.mpr`, `Eq.symm`, `Eq.trans`). §2 (a `survives` starter prints the surviving hand mutants' `WHAT.md` lines): **deferred, later**. Reason: wording only; the starter verdict is right, and no Mastery item uses `survives`.
