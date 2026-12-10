<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-26 `ai-check` counts a generated enum lemma as a contract theorem (engine owner)

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open request (engine owner). Not blocking. Recorded 2026-12-02 by the chapter 26 fixer, round 2.

## Evidence

Command, from the repository root:

```sh
./prove ai-check chapters/26-state-machines/ai/3-agent-handoff-ok/output/Limiter.lean.txt --against chapters/26-state-machines/ai/3-agent-handoff-ok/contract/CONTRACT.lean --spec spec --impl next
```

Output (2026-12-02): `contract: 4 theorems to prove, 1 definition to write`, then four axiom lines, the last `axioms of Limiter.Act.ofNat_ctorIdx: none`. The contract (`ai/3-agent-handoff-ok/contract/CONTRACT.lean`) states three theorems, `next_sound`, `next_complete` and `next_serves`. `Act` is an enumeration (`deriving Repr, DecidableEq`), and Lean generates `Act.ofNat_ctorIdx` for it; `ai-check` takes that declaration for a contract theorem. The 26-05 contract (`impl/contract/CONTRACT.lean`) is not affected: its `Act` has a constructor with an argument (`deliver (k : Nat)`), and the count there is the four real statements.

## What the chapter does now

`ai/3-agent-handoff-ok/README.md` step 1 says that the fourth line, `Act.ofNat_ctorIdx`, is a lemma Lean generates for the enumeration, not a contract statement, and that the contract has three. The LAB of lesson 26-05 says the same in one sentence, so a learner who meets the extra line in 26-ai3 has been told what it is.

## Request

Leave auto-generated declarations (those Lean marks as implementation details or auxiliary, such as `ofNat_ctorIdx`, `ctorIdx`, `noConfusion`, `sizeOf_spec` and the `*.eq_*` equation lemmas) out of the contract count and the per-theorem axiom lines of `./prove ai-check --against`, so that `contract:` counts only the declarations the contract's author wrote. When it lands, the chapter drops the sentence from 26-ai3 step 1 and from the 26-05 LAB.

## Engine owner resolution (branch fixes, 2026-12-02)

Resolved (see open-26-05-requests.md §3): `contract: 3 theorems to prove, 1 definition to write`; the 26-ai3 README sentence is gone.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done. No engine item open.
