<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-09-06 The `my-proofs` template's executable comment names the wrong module

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open (owner: the `my-proofs` template, `my-proofs-template/`). Not blocking. Recorded 2026-12-01 by the chapter 09 fixer, round 2. It restates `open-09-integrator-requests.md` §5 for the template's own owner, since the template is not chapter-owned.

## Evidence

`my-proofs-template/core/export/lakefile.toml` ends with:

```toml
# An executable, for example the program of lesson 09-06 (its `def main : IO Unit` in Main.lean):
# [[lean_exe]]
# name = "sortlines"
# root = "MyProofs.Main"
```

Lesson 09-06, LAB step 2, has the learner copy `examples/SortLines.lean` to `my-proofs/SortLines.lean` and set `root = "MyProofs.SortLines"`. A learner who follows the comment instead points `root` at `MyProofs.Main`, a module that does not exist, and `lake build` fails.

## What the chapter does now

LAB step 2 says "Each file `X.lean` in `my-proofs/` becomes the module `MyProofs.X` of your library, so your copy is `MyProofs.SortLines`", shows the three lines with `root = "MyProofs.SortLines"`, and tells the learner to point `root` at their file's module. The chapter does not depend on the change.

## Request

Change the comment to name the lesson's module, for example:

```toml
# An executable, for example the program of lesson 09-06: copy its SortLines.lean into
# my-proofs/, then uncomment these lines (each file X.lean becomes the module MyProofs.X).
# [[lean_exe]]
# name = "sortlines"
# root = "MyProofs.SortLines"
```

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved.** `my-proofs-template/core/export/lakefile.toml` now reads "copy its SortLines.lean into my-proofs/, then uncomment these lines (each file X.lean becomes the module MyProofs.X)" with `root = "MyProofs.SortLines"`.
