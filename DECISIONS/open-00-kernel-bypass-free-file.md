<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-00 A free-file check passes a theorem the kernel never checked

Status: open (engine owner). Not blocking: chapter 00 now states the limit and scopes its claims. Recorded 2026-11-30 by the chapter 00 fixer, round 2.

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

- 00-04 trunk: ordinary tactics and helpers cannot get a wrong proof accepted; a file can add a basic principle (the axiom list shows it) or run code of its own (`import Lean`) that switches the checker off for a declaration, which nothing in the output shows. It shows `:::expected 00-the-claim-that-held/demos/KernelBypass` and says that a check of a file on its own does not check its proofs a second time, while the graded check of an exercise refuses `import Lean` and replays every proof in a separate process. The three conditions are scoped to "a file that runs no code of its own and switches no check off (no `import Lean` line, no `set_option debug` line)".
- 00-04 `:::deeper` shows the demo's theorem and its pinned `#print axioms` line, and names lessons 41-05 and 45-04 for re-checking a file you did not write. Card 00-04-b and `CONCEPTS.md` 00-04 say the same.
- Nothing in the chapter says that `./prove check <file>` or `./prove axioms` replays a free file.

## Request

On free files (`./prove check <path>`, `./prove axioms <path>`):

1. Warn when the file has `import Lean` (or any import outside `Init`/`Std`), or sets any `debug.*` option, for example "this file runs code of its own while Lean reads it; its proofs were not replayed by the kernel".
2. Better: run the same clean-process kernel replay (check 6) on the file's declarations, and report a failure as on items. Then the 00-04 sentence "a check of a file on its own does not check its proofs a second time" becomes false; the chapter will change it when this lands (the demo's generated output will change, and `./prove dev facts --check` will flag the page).
