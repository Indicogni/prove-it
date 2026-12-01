<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-09-06 The `my-proofs` template's executable comment names the wrong module

Status: open (owner: the `my-proofs` template, `my-proofs-template/`). Not blocking. Recorded 2026-12-01 by the chapter 09 fixer, round 2. It restates `open-09-integrator-requests.md` §5 for the template's own owner, since the template is not chapter-owned.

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
