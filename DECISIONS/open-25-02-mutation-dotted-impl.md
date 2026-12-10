<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-25-02 Mutation: a dotted implementation name is not forbidden in the learner's statement

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner, `tools/Prove/MutationRun.lean`). Not blocking since 2026-12-02: `25-02-ex2` ships the `kills` workaround of `DECISIONS/open-25-03-mutation-dotted-impl.md` (see "Chapter integrator" below). Recorded 2026-12-01 by the 25-02 lesson builder.

## Evidence

`25-02-ex2` (`chapters/25-refinement/exercises/02-ex2-the-push-contract/`) is a mutation item whose implementation is a structure method: `mutation = { spec = "spec", impl = "RingBuf.push", … }`. Its statement needs the type `RingBuf`, so the vocabulary lists `"RingBuf"`, and `vocabAllows` lets that entry cover every `PushContract.RingBuf.*` constant, as documented. The implementation itself should still be refused (`Grade/Vocabulary.lean`: "Never, whatever the vocabulary says: the implementation and the mutants"), but it is not:

```text
$ ./prove dev vacuity 25-02-ex2
25-02-ex2  spec  always true: caught (check 17 must fail)
25-02-ex2  spec  always false: caught (a locked theorem is false for it: `¬PushContract.spec PushContract.RingBuf.push`)
25-02-ex2  spec  mentions the implementation: NOT CAUGHT (check 11 must fail)
25-02-ex2  spec  inlines a copy of the implementation: caught (check 11 must fail)
```

A learner statement that compares with the reference passes every check (scratch copy, `./prove --root <copy> check 25-02-ex2`):

```lean
def spec (push : RingBuf → Nat → RingBuf) : Prop :=
  ∀ p : RingBuf × Nat, p.1.Inv → (push p.1 p.2).view = (RingBuf.push p.1 p.2).view
```

→ "goal met: pass … vocabulary respected; every wrong version rejected".

Cause: `planMutation` builds `forbid := #[pre ++ implShort]`, where `implShort` is the last component of `m.impl`. For `impl = "RingBuf.push"` in namespace `PushContract` that is `PushContract.push`, which `nameMatches` never equates with `PushContract.RingBuf.push`.

## What the chapter does now

The item ships with `impl = "RingBuf.push"`, the name the lesson and the chapter use (CHAPTER 25 SHARED NOTES §3: implementation names are `RingBuf.*`). The README tells the learner that the statement may not use `RingBuf.push`. Until the fix lands, a statement that names it is not refused by the grader. No other item of chapter 25 is affected yet; the gate's interface may be (a memo table's lookup method).

## Request

In `planMutation`, forbid the implementation by its full name as well: `forbid := #[pre ++ m.impl, pre ++ implShort]` (or only `pre ++ m.impl`, if no item relies on the short form). Add a selftest variant with a dotted `impl`. Restore step for the chapter: none in course files; rerun `./prove dev vacuity 25-02-ex2` (all four probes caught), and append "Chapter applied" here.

## Chapter integrator (2026-12-02)

Applied the 25-03-ex2 workaround to `25-02-ex2`: its `check.toml` now also sets `kills = ["spec_ref"]`, with a comment naming this file. Check 11 then counts `RingBuf.push` as an object of `spec_ref` and refuses it in `spec`.

- `./prove dev vacuity 25-02-ex2`: all four probes caught ("mentions the implementation: caught (check 11 must fail)").
- `./prove check 25-02-ex2 --reference`: "goal met: pass … vocabulary respected; every wrong version rejected; hidden checks pass; tactics within the 25-02 policy".
- The cheat statement above, proved by `intro p _` and `rfl`, on a scratch copy: "goal not met: expected pass, got 1 failed check", "vocabulary: `spec` uses `PushContract.RingBuf.push`, one of the objects the locked theorems name …".

Restore step when the engine fix lands: remove `kills = ["spec_ref"]` and its comment from the 25-02-ex2 `check.toml`, rerun the two commands above, and append "Chapter applied" here.

## Engine owner resolution (branch fixes, 2026-12-02)

Partly resolved: `planMutation` forbids the full dotted name (`pre ++ m.impl`), so `Meter.record` written in a learner statement fails check 11. The other parts of the mutation requests (polymorphic implementations, match arms on the next line, curried probes) remain open.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done: `planMutation` forbids the full dotted name (`pre ++ m.impl`). The other mutation requests are tracked in open-25-01 (§2, §3) and open-24-03.
- Restore step (chapter 25, optional): remove `kills = ["spec_ref"]` and its comment from the 25-02-ex2 `check.toml`, rerun `./prove dev vacuity 25-02-ex2` and `--reference`.
