<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-12-05 The comparator rung is not in force yet

Status: open question (engine owner: §1; CI owner: §2). Not blocking for the chapter's definition of done; it decides what 12-05, the gate READMEs and figure I60 may say about the top rung. Recorded 2026-12-01 by the chapter 12 fixer (round 1).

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
