<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-26-mx Honest `Fin` statements in the Mixed item (engine owner)

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open request (engine owner). Not blocking. Recorded 2026-12-02 by the chapter 26 fixer, round 1.

## Evidence

Item `26-mx` (`chapters/26-state-machines/exercises/mx-tokens-that-wrap/`) asks for `LeaderNotFenced s` over a store whose fields are `Fin 256`. A learner who writes the honest `s.fence.val ≤ s.issued.val` gets, from `./prove check 26-mx` on a scratch copy:

```text
policy: `Fin.val` is a real library name, but it is not introduced in the course yet, so it cannot be used here; write it from what the course has introduced (line 78, WrappingTokens.LeaderNotFenced)
```

`Fin` is introduced in 21-03, and `.val` is how the course reads a `Fin` as a number elsewhere. The round-1 reviewer also met the vocabulary refusing `Fin` literals in the same definition. The `_proof_n` auxiliaries that Lean generates for `⟨n, by omega⟩` in the new `kills_one_ahead` statement are not reported, but a learner statement that builds a `Fin` from a proof may meet them.

## What the chapter does now

The README says to compare the two `Fin 256` fields directly with `≤` and that the grader refuses `Fin.val`. The kills now include `kills_one_ahead`, a family over `n` that refutes a fence one above the newest token, so a statement that is wrong by a small offset fails a kill instead of passing.

## Request

Register `Fin.val` as introduced with `Fin` (21-03) on every path, and let check 11 treat the auxiliary `_proof_<n>` declarations of a learner definition as part of it.

## Engine owner resolution (branch fixes, 2026-12-02)

Resolved: `Fin.val` is registered with `Fin n` at 21-03, and check 11 follows `_proof_<n>` auxiliaries as part of the learner definition. Verified on a scratch copy: `s.fence.val ≤ s.issued.val` passes 26-mx. Applied: the README no longer says the grader refuses `.val`.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done. No engine item open.
