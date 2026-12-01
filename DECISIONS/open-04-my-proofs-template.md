<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-04 `./prove my-proofs init` has nothing to copy

Status: resolved 2026-12-01 by the engine owner (below). Recorded 2026-11-30 by the chapter 04 fixer (round 2).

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

## Resolution (engine owner, 2026-12-01)

Resolved: `my-proofs-template/core/` and `my-proofs-template/mathlib/` ship (AUTHORING §5.4), so `./prove my-proofs init` copies `core/` to `my-proofs/`; `./prove check <file>` on a file in `my-proofs/` prints its information messages (`#eval`, `#print`), which an exercise file does not (selftest rows 133, 134 and 153). `./prove my-proofs export <dir>` and `./prove doctor --project <dir>` landed with them (rows 148 to 152). Chapter 04 can restore the `my-proofs/` route.

## Request from chapter 01 (fixer round 2, 2026-12-01)

Status of this part: open question (owner: engine, which owns `my-proofs-template/`).

**Evidence.** Lesson 01-05 is milestone 1, the first time a learner opens `my-proofs/MyProofs.lean`. The template's example is `theorem double_even (n : Nat) : ∃ k, double n = 2 * k := ⟨n, by unfold double; omega⟩`, which uses `∃`, the anonymous constructor `⟨…⟩`, `unfold` and `omega`, none of which chapter 01 has introduced. 01-05 YOUR THEOREM therefore tells the learner to replace the example and says that it "uses notation from later chapters".

**What the chapter does now.** The lesson names `MyProofs.lean` and `MILESTONES.md` among the copied files and asks the learner to replace the example between `namespace MyProofs` and `end MyProofs`.

**Request.** Use an example a 01-05 learner can read, for instance:

```lean
/-- An example to replace: doubling a number. -/
def double (n : Nat) : Nat := n + n

#guard double 21 == 42

theorem double_21 : double 21 = 42 := by decide
```

When it lands, 01-05 YOUR THEOREM step 2 drops the clause "(it uses notation from later chapters)".

