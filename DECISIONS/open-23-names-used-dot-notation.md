<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-23 `names_used` misses dot notation and accepts an unused `have`

Status: engine side triaged 2026-12-08, engine requests resolved 2026-12-08 (Mastery pre-flight) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open, not blocking (the chapter's READMEs and hints steer learners to the forms the check sees). Recorded 2026-12-02 by the chapter 23 fixer (round 1). Owner: engine owner (`Grade.skillProblems`, `names_used`).

## Evidence

On a scratch copy with the chapter 23 construct rows added by hand (`.prove-out/scratch/23-fixer/course`), four answers to `23-01-ex1` (`names_used = { toNat_le_of_le = ["UInt64.le_iff_toNat_le"] }`), each written into the GAP and graded with `./prove --root <copy> check 23-01-ex1`:

| Answer | Verdict |
|---|---|
| `rw [UInt64.le_iff_toNat_le] at h; omega` | goal met: pass |
| `exact (UInt64.le_iff_toNat_le).1 h` | goal met: pass |
| `exact UInt64.le_iff_toNat_le.mp h` | not met: "`toNat_le_of_le` must use `UInt64.le_iff_toNat_le` in your part of its proof" |
| `exact h` | not met: same message (the proof compiles: `demos/ExactH.lean`, pinned) |

The dotted form `UInt64.le_iff_toNat_le.mp h` uses the lemma, so refusing it is a false negative: the check seems to compare the written identifier `UInt64.le_iff_toNat_le.mp` (or its resolved constant `Iff.mp`) with the required name, instead of looking for the required constant among the constants the identifier resolved to.

The other direction is a false positive: a `have _ := UInt64.le_iff_toNat_le` line that the proof never uses satisfies the check, because the name occurs in the learner's part. AUTHORING §7.8 already says the unused-hypothesis linter is defeated by `have _ := h`; `names_used` has the same gap.

## What the chapter does now

- `23-01-ex1` README step 1 and hint 3 recommend `rw [UInt64.le_iff_toNat_le] at h` or `(UInt64.le_iff_toNat_le).1 h`, and say that the dotted `.mp` form and a bare `exact h` are refused.
- Lesson 23-01 has a fold, backed by `demos/ExactH.lean`, that says why `exact h` compiles and why the item still asks for the named lemma.
- `23-04-ex2` asks the learner to state a helper `sub_toNat_of_lt` and requires its name in `safeIndex_iff`; the same `have` gap applies there, and its protected `EXPLAIN.md` says so.
- `AUDIT-LOG/23.md` records the gap.

## Request

1. Treat `X.mp`, `X.mpr`, `X.1`, `X.2`, `(X).1` and `X.symm` (any projection or dot call whose head resolves to the required constant `X`) as a use of `X`.
2. Count a name as used only if it occurs in the proof term after dead `have`/`let` bindings are removed (the same pass §7.8 describes for `hypotheses = "all-used"`).

Selftest rows: the four answers above with the verdicts pass, pass, pass, refused; plus `have _ := UInt64.le_iff_toNat_le; exact h`, refused.

**Round 2 (2026-12-02), chapter workaround.** A round-2 reviewer confirmed that an unused `have _x := @Lemma` followed by `grind` passes `names_used`. The chapter now denies `grind` on the gate, the twin, 23-01-ex1, 23-01-ex2, 23-01-ex2m, 23-04-ex1, 23-04-ex2 and 23-04-ex2m, and in `checksum_toNat` of 23-mx (`tactics_deny_by_name`); gate mutant M10 and twin mutant M8 record the attack and are refused. §2 (a dead `have` should not satisfy `names_used`) stays open: without `grind`, a dead `have` plus a proof by other library lemmas still passes the check.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- **Resolved 2026-12-08**: `names_used` reads the elaborated proof (the clean process reports each learner declaration's live constants, `GradeReport.uses`, after dead `have`/`let` bindings are removed): `UInt64.le_iff_toNat_le.mp h` counts as a use, `have _x := @UInt64.le_iff_toNat_le` followed by `exact h` does not ("… a name your proof writes but never uses (an unused `have`) does not count"). Checked on a scratch copy of `23-01-ex1`; selftest rows 291 and 292. A name that is not a constant (a hypothesis, a tactic word) keeps the written-word reading.
- Restore step (chapter 23): the READMEs and hint 3 of 23-01-ex1 may allow the dotted `.mp` form, and the `grind` denials added only for this gap may be reviewed by the chapter owner.
