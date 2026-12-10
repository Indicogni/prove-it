<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-12-05 The comparator rung is not in force yet

Status: engine side triaged 2026-12-08, engine requests resolved 2026-12-08 (Mastery pre-flight) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open question (engine owner: §1; CI owner: §2). Not blocking for the chapter's definition of done; it decides what 12-05, the gate READMEs and figure I60 may say about the top rung. Recorded 2026-12-01 by the chapter 12 fixer (round 1).

## 1. `./prove check --sandbox` is a stub (engine owner)

**Evidence.** On the build machine, 2026-12-01:

```text
$ ./prove check 12-05-ex1 --sandbox
not implemented yet: Prove.cmdSandbox (a Phase 0 stub; see tools/ARCHITECTURE.md)
```

`./prove help` still documents `--sandbox` as working ("the same item through `lake comparator` (bwrap); prints "checked in a sandbox"").

**What the chapter does now.** 12-05 calls comparator "the planned top rung" and says its CI job and `./prove check --sandbox` "are still being brought up, so this rung is not in force yet: today the ladder you can climb ends at kernel replay". The second `:::deeper`, `:::not-proved` and card `12-05-a` say the same. Figure I60's top rung reads "planned, not in force". `gate/README.md` and `gate/twin/README.md` ("How much to trust a local pass") say that no sandboxed verdict is in force until the command and the CI job land. The insider remark "the course's engine was shown doing that while it was designed" is gone.

**Request.** Implement `Prove.cmdSandbox` (AUTHORING §8.2), or change `./prove help` to say it is a stub. When it lands, tell the chapter: the 12-05 paragraph, the deeper fold, the not-proved block, card `12-05-a`, I60 and both gate READMEs then return to "the course runs it in CI" wording, quoting a generated sandbox verdict.

## 2. The comparator CI job (CI owner)

**Evidence.** `.github/workflows/` has no job that runs `lake comparator` on chapter 12 items (AUTHORING §11 lists it).

**Request.** Add the job, or record in AUTHORING §11 when it is expected. Same restore list as §1.

## Integrator resolution (2026-12-01)

- **§2: resolved as a record.** The comparator job exists (`.github/workflows/proofs.yml`, job `comparator`, non-blocking per owner ruling 6) and runs `./prove check --all --sandbox`, which covers chapter 12's references with every other; it grades nothing until the engine's `--sandbox` lands (still a stub). AUTHORING §11 already describes the job, so no date is added there; the engine owner's feature table schedules `--sandbox`.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1:** **Resolved (help text); the command is estimated.** `./prove help` now says that `--sandbox` is not built yet and prints "not implemented yet". `Prove.cmdSandbox` (comparator in a self-contained copy, bwrap) is about 200 lines and lands before Release 1's CI sandbox job.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 **resolved 2026-12-08**: `./prove check … --sandbox` is built (`Prove.Sandbox`, selftest row 287): after Layer A, each Lean file that passed goes through `lake comparator` in a self-contained project and prints "checked in a sandbox"; `./prove doctor` says whether the sandbox can run here and why not. Core items only; math-package items are reported as not supported yet.
