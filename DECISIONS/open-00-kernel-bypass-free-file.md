<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-00 A free-file check passes a theorem the kernel never checked

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open (engine owner). Not blocking: chapter 00 now states the limit and scopes its claims. Recorded 2026-11-30 by the chapter 00 fixer, round 2.

## Evidence

The round-2 review reproduced it in `.prove-out/KernelBypass.lean`; the chapter now ships the same thing as a read-only demo, `chapters/00-the-claim-that-held/demos/KernelBypass.lean` (`expect = "pass"`). A `run_cmd` block, with `import Lean` and `set_option debug.skipKernelTC true in`, calls `addDecl` with a theorem `unchecked : False := True.intro`; then `theorem one_eq_two : (1 : Nat) = 2 := unchecked.elim`. Lean elaborates the file with no error and no warning, and `#print axioms one_eq_two` (pinned by `#guard_msgs` in the demo) prints `'KernelBypass.one_eq_two' does not depend on any axioms`.

The course's commands on a free file (2026-11-30, pinned toolchain):

```text
$ ./prove check chapters/00-the-claim-that-held/demos/KernelBypass.lean
00-the-claim-that-held/demos/KernelBypass  KernelBypass.lean
elaborated: no errors
goal met: pass  (no sorry; axioms: none)

$ ./prove axioms .prove-out/KernelBypass.lean
theorem bad2: axioms: none (within the allow-list)
theorem reallyFalse: axioms: none (within the allow-list)
```

So neither `./prove check <file>` nor `./prove axioms <file>` catches it on a free file. A graded item does: check 5 (`Grade/Imports`) refuses `import Lean` in core items, and check 6 (`Grade/Replay`, ARCHITECTURE §8.5) replays every learner constant through the kernel in the clean process, read with `loadExts := false`. Neither runs on a free file. Also: `set_option debug.skipKernelTC true` is accepted in a file with no `import Lean` (`lake env lean` on a two-line file, no error), so a free file does not need `import Lean` to switch the kernel off for a declaration the elaborator accepted.

## What the chapter does now

- 00-04 trunk (since the spine fixer pass of 2026-12-01, which moved density out of the trunk): ordinary tactics and helpers cannot get a wrong proof accepted; a file can add a basic principle (the axiom list shows it) or run code of its own that gets past the checker with no sign in the output, and the graded check of an exercise refuses that code and checks every proof again in a separate, clean process. The three conditions are scoped to "a file that runs no code of its own".
- 00-04 `:::deeper For later: a file that switches the checker off` (end of "Who does the checking") explains `import Lean`, shows the demo's theorem and its pinned `#print axioms` line, quotes the free-file verdict through `{{fact …KernelBypass verdict}}` and `warnings` (no `:::expected` any more), says the graded check replays every proof and that replay fails, and names lessons 41-05 and 45-04 for re-checking a file you did not write, and chapter 23. Card 00-04-b and `CONCEPTS.md` 00-04 say the same.
- Nothing in the chapter says that `./prove check <file>` or `./prove axioms` replays a free file.

## Request

On free files (`./prove check <path>`, `./prove axioms <path>`):

1. Warn when the file has `import Lean` (or any import outside `Init`/`Std`), or sets any `debug.*` option, for example "this file runs code of its own while Lean reads it; its proofs were not replayed by the kernel".
2. Better: run the same clean-process kernel replay (check 6) on the file's declarations, and report a failure as on items. Then the 00-04 sentence "a check of a file on its own does not check its proofs a second time" becomes false; the chapter will change it when this lands (the demo's generated output will change, and `./prove dev facts --check` will flag the page).

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request 1:** **Resolved.** `./prove check <file>` on a file outside an item prints an advice line for each construct that switches a check off or trusts compiled code: an import outside `Init` and `Std`, a `debug.*` option, `set_option maxHeartbeats 0`, `native_decide` and `decide +native` ("advice: banned construct in graded work: `import Lean`; a file that imports more than `Init` and `Std` can run code of its own while Lean reads it, and a check of the file on its own does not re-check its proofs in a clean process"). `Prove.freeFileAdvice` in `tools/Prove/Check.lean`; build-time `#guard`; selftest row 236. The demo's generated output changes accordingly (`./prove dev facts` was rerun).
- **Request 2:** **Deferred, with an estimate.** The clean-process replay on a free file needs the worker's `.olean` and a grading request with an empty challenge: about 40 lines (`checkPlainFile` and `Grade.Cli`). It lands with `./prove ai-check` (before 26-05), which needs the same path. Until then the 00-04 sentence stays true, and Request 1's advice line names the limit on the file itself.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Request 2 done: the free-file kernel replay landed with `./prove ai-check` (2026-12-01, branch preparation; selftest row 252). No engine item open.
