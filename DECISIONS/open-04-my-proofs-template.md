<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-04 `./prove my-proofs init` has nothing to copy

Status: open, engine/integrator. **Blocking** for two chapter 04 steps (the 04-05 IN YOUR EDITOR predict-then-check, and step 3 of the Stretch `04-05-ex3`), which use a workaround until this lands. Recorded 2026-11-30 by the chapter 04 fixer (round 2).

## Evidence

From the repository root:

```text
$ ./prove my-proofs init
course problem: my-proofs-template/core is missing, so there is nothing to copy
$ ls my-proofs-template
ls: cannot access 'my-proofs-template': No such file or directory
```

`./prove help` documents the command as "copy my-proofs-template/{core,mathlib} to gitignored my-proofs/ or math/my-proofs/".

## What the chapter does now

- 04-05 IN YOUR EDITOR: the learner adds the fourth proof of the share check and its `#print` directly above `end WriteTheTerm` in the 04-05-ex1 file, reads the output in the Infoview (or, in the terminal, in the raw log `.prove-out/04-05-ex1.log` that `./prove check 04-05-ex1` names, since the check refuses lines outside the GAP), then deletes the lines.
- 04-05-ex3 step 3: the same with `#print release_ok` and `#print share_chain` above `end TermBehindScript`, deleted before the final check.

Both routes were run once on a scratch copy (`./prove --root .prove-out/fix04r2/scratch check 04-05-ex1` and `… 04-05-ex3`): the raw log holds `line 54:0: information: theorem WriteTheTerm.share_ready_one : …` and `line 51:0: information: theorem TermBehindScript.release_ok : …`.

## Request

Ship `my-proofs-template/core/` (a Lake project pinned to the course toolchain, with a `MyProofs.lean` root and a short README), so `./prove my-proofs init` works. Optionally, let `./prove check <file>` print `info` messages (such as `#print` output) of a file in `my-proofs/`.

When it lands, chapter 04 restores the `my-proofs/` route in both places: copy `ThreeWays.lean` (04-05) or the Stretch file (04-05-ex3) into `my-proofs/` and add the `#print` lines there, so the exercise files are never edited outside their GAPs.
